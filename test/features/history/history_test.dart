import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/app_game.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/features/history/infrastructure/history_client.dart';
import 'package:front/features/history/ui/battle_history_screen.dart';
import 'package:front/features/history/ui/widgets/player_stats_card.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// История боёв и статистика игрока (TASK-59).

class _FakeClient extends Fake implements HistoryClient {
  final List<BattleHistoryPage> pages;
  final List<DateTime?> requests = [];

  _FakeClient(this.pages);

  @override
  Future<BattleHistoryPage> history({DateTime? before}) async {
    requests.add(before);
    return pages[requests.length - 1];
  }
}

BattleHistoryEntry _entry(String id, {ExitReason reason = ExitReason.battleFinished}) => BattleHistoryEntry(
  battleId: id,
  startedAt: DateTime.utc(2026, 1, 1, 12),
  duration: const Duration(minutes: 2, seconds: 5),
  participants: 6,
  exitReason: reason,
  hitsDealt: 4,
  hitsTaken: 2,
  eliminations: 1,
);

Widget _host(Widget child, {List<Override> overrides = const []}) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(
    locale: const Locale('ru'),
    localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
    supportedLocales: S.delegate.supportedLocales,
    home: child,
  ),
);

class _CapturingHttp implements AuthorizedHttpClient {
  final List<(String, Map<String, dynamic>?)> gets = [];

  @override
  Future<HttpResponse> get(String path, {Map<String, dynamic>? query}) async {
    gets.add((path, query));
    return const HttpResponse(statusCode: 200, body: '{}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('история и статистика — по игре сборки (TASK-60)', () async {
    final http = _CapturingHttp();
    final client = HistoryClient(http, game: AppGame.spinSword);

    await client.history();
    await client.stats();

    expect(http.gets[0].$2!['game'], 'GAME_SPIN_SWORD');
    expect(http.gets[1].$1, '/battle/stats');
    expect(http.gets[1].$2, {'game': 'GAME_SPIN_SWORD'});
  });

  group('разбор ответа gateway', () {
    test('история: строки, причина выхода, следующая страница', () {
      final page = HistoryClient.parseHistory('''{"history": {"items": [
        {"battleId": "b1", "startedAt": "2026-01-01T12:00:00Z", "durationSeconds": 125, "participants": 6,
         "exitReason": "EXIT_ELIMINATED", "hitsDealt": 4, "hitsTaken": 2, "eliminations": 1},
        {"battleId": "b2", "startedAt": "2026-01-01T11:00:00Z"}
      ], "nextBefore": "2026-01-01T10:00:00Z"}}''');

      expect(page.items.map((i) => i.battleId), ['b1', 'b2']);
      expect(page.items[0].duration, const Duration(seconds: 125));
      expect(page.items[0].exitReason, ExitReason.eliminated);
      expect(page.items[1].exitReason, ExitReason.inBattle);
      expect(page.nextBefore!.isAtSameMomentAs(DateTime.utc(2026, 1, 1, 10)), isTrue);
      expect(HistoryClient.parseHistory('{"history": {}}').nextBefore, isNull);
    });

    test('детали и статистика; неизвестный бой — null', () {
      final details = HistoryClient.parseDetails('''{"details": {"battleId": "b1", "startedAt": "2026-01-01T12:00:00Z",
        "participants": [{"profileId": "p1", "eliminations": 2, "exitReason": "EXIT_BATTLE_FINISHED"}]}}''')!;

      expect(details.finishedAt, isNull);
      expect(details.participants.single.exitReason, ExitReason.battleFinished);
      expect(HistoryClient.parseDetails('{}'), isNull);

      final stats = HistoryClient.parseStats('{"stats": {"battles": 3, "survived": 1, "bestEliminations": 4, "bestBattleId": "b2"}}');
      expect([stats.battles, stats.survived, stats.bestEliminations], [3, 1, 4]);
      expect(stats.bestBattleId, 'b2');
    });
  });

  group('экраны', () {
    testWidgets('история: строки с итогом и счётчиками; подгрузка следующей страницы', (tester) async {
      final client = _FakeClient([
        BattleHistoryPage([for (var i = 0; i < 20; i++) _entry('b$i')], DateTime.utc(2026)),
        BattleHistoryPage([_entry('old', reason: ExitReason.eliminated)], null),
      ]);

      await tester.pumpWidget(_host(const BattleHistoryScreen(), overrides: [historyClientProvider.overrideWithValue(client)]));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('history-b0')), findsOneWidget);
      expect(find.text('Дожил до конца'), findsWidgets);
      expect(find.textContaining('Участников: 6'), findsWidgets);
      expect(find.textContaining('2 мин 5 с'), findsWidgets);

      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();

      expect(client.requests, [null, DateTime.utc(2026)]);
      expect(find.byKey(const ValueKey('history-old')), findsOneWidget);
      expect(find.text('Выбыл'), findsOneWidget);
    });

    testWidgets('история пуста', (tester) async {
      final client = _FakeClient([const BattleHistoryPage([], null)]);

      await tester.pumpWidget(_host(const BattleHistoryScreen(), overrides: [historyClientProvider.overrideWithValue(client)]));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('historyEmpty')), findsOneWidget);
    });

    testWidgets('статистика в профиле: значения и лучший бой', (tester) async {
      await tester.pumpWidget(_host(const Scaffold(body: PlayerStatsView(stats: PlayerStats(
        battles: 12, survived: 5, eliminations: 30, hitsDealt: 80, hitsTaken: 40, bestEliminations: 7, bestBattleId: 'b9',
      )))));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.byKey(const ValueKey('statsBattles'))).data, '12');
      expect(tester.widget<Text>(find.byKey(const ValueKey('statsSurvived'))).data, '5');
      expect(find.text('Лучший бой: 7 выбиваний'), findsOneWidget);
    });

    testWidgets('статистика без боёв — без кнопки лучшего боя', (tester) async {
      await tester.pumpWidget(_host(const Scaffold(body: PlayerStatsView(stats: PlayerStats()))));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('statsBest')), findsNothing);
    });
  });
}
