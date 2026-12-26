import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/battle_list/ui/arena_icon.dart';
import 'package:front/features/battle_list/ui/battle_list_screen.dart';
import 'package:front/features/game/domain/battle_list_item.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/api/battle_client_provider.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class _FakeHttp implements AuthorizedHttpClient {
  final List<Object?> queries = [];

  static const _public =
      '{"items":[{"battleId":"b1","arena":"ARENA_COLUMN","players":2,"bots":8,"size":20,"createdAt":"2020-01-01T00:00:00Z"},'
      '{"battleId":"full","arena":"ARENA_COLUMNS","players":2,"size":2}]}';
  static const _private = '{"items":[{"battleId":"p1","bots":6,"size":8,"private":true}]}';

  /// Ответ вместо [_public].
  String? public;

  /// Идёт выкладка (TASK-156).
  bool maintenance = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    expect(invocation.positionalArguments.first, '/battle/list');
    final query = invocation.namedArguments[#query] as Map;
    queries.add(query);
    final body = query['private'] == '1' ? _private : public ?? _public;
    return Future.value(HttpResponse(
      statusCode: 200,
      body: maintenance ? '${body.substring(0, body.length - 1)},"maintenance":true}' : body,
    ));
  }
}

/// Список боёв (TASK-100).
void main() {
  late _FakeHttp http;
  late List<(String?, Object?)> opened;

  Future<void> show(WidgetTester tester) async {
    http = _FakeHttp();
    opened = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [battleClientProvider.overrideWithValue(BattleClient(http))],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: const BattleListScreen(),
          onGenerateRoute: (settings) {
            opened.add((settings.name, settings.arguments));
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const Scaffold());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndBack(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
  }

  testWidgets('бой: арена, места; смотреть и присоединиться; в заполненный не войти', (tester) async {
    await show(tester);

    // TASK-108: арену показывает карта, без подписи.
    expect(tester.widgetList<ArenaIcon>(find.byType(ArenaIcon)).map((i) => i.arena), [ArenaKind.column, ArenaKind.columns]);
    expect(find.text('Участников: 10 · мест: 20'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('join-full'))).onPressed, isNull);
    // TASK-147: сколько бой идёт; без времени создания — не пишем.
    expect(find.byKey(const ValueKey('elapsed-b1')), findsOneWidget);
    expect(find.byKey(const ValueKey('elapsed-full')), findsNothing);

    await tapAndBack(tester, const ValueKey('watch-b1'));
    await tapAndBack(tester, const ValueKey('join-b1'));
    await tapAndBack(tester, const Key('createNoBots'));

    expect(opened, [
      ('/battle/watch', 'b1'),
      ('/battle/join', 'b1'),
      ('/battle/create-no-bots', null),
    ]);
  });

  testWidgets('TASK-210: свободный бой есть — такой же не создать; заполненный не мешает', (tester) async {
    const bots = Key('createWithBots');
    const noBots = Key('createNoBots');
    bool active(Key key) => tester.widget<ElevatedButton>(find.byKey(key)).onPressed != null;
    Future<void> answer(String items) async {
      http.public = '{"items":[$items]}';
      await tester.pump(BattleListScreen.refreshInterval);
      await tester.pumpAndSettle();
    }

    await show(tester);
    expect((active(bots), active(noBots)), (false, true));
    expect(find.text('Есть свободный бой'), findsOneWidget);
    expect(find.byKey(const Key('createWithBots-free')), findsOneWidget);

    await answer('{"battleId":"n","players":1,"size":20,"noBots":true}');
    expect((active(bots), active(noBots)), (true, false));

    await answer('{"battleId":"n","players":2,"size":2,"noBots":true},{"battleId":"b","bots":2,"size":2}');
    expect((active(bots), active(noBots)), (true, true));

    // Бой с базами (TASK-209) обычному не мешает и в списке отмечен.
    await answer('{"battleId":"t","bots":4,"size":20,"teams":3}');
    expect((active(bots), active(noBots)), (true, true));
    expect(tester.widget<Text>(find.byKey(const ValueKey('teams-t'))).data, '3');
    expect(find.text('Есть свободный бой'), findsNothing);
    await tapAndBack(tester, bots);
    expect(opened.last, ('/battle/create', null));
  });

  testWidgets('пасхалка: 7 быстрых нажатий на заголовок — приватные, только смотреть; ещё 7 — обратно', (tester) async {
    await show(tester);
    final title = find.byKey(const Key('battleListTitle'));

    for (var i = 0; i < 6; i++) {
      await tester.tap(title);
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Пауза — счёт заново.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Приватные бои'), findsNothing);
    await tester.pump(const Duration(seconds: 1));

    Future<void> secret() async {
      for (var i = 0; i < 7; i++) {
        await tester.tap(title);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    await secret();
    expect(find.text('Приватные бои'), findsOneWidget);
    expect(find.byKey(const ValueKey('watch-p1')), findsOneWidget);
    expect(find.byKey(const ValueKey('join-p1')), findsNothing);
    expect(http.queries.last, containsPair('private', '1'));
    // TASK-200: следующий бой зритель берёт из того же списка.
    await tapAndBack(tester, const ValueKey('watch-p1'));
    expect(opened.last, ('/battle/watch-private', 'p1'));

    await secret();
    expect(find.byKey(const ValueKey('join-b1')), findsOneWidget);
  });

  test('сколько идёт бой: м:сс, с часа — ч:мм:сс; часы клиента отстают — 0:00 (TASK-147)', () {
    final created = DateTime.utc(2026, 1, 1, 12);
    final item = BattleListItem(id: 'b', arena: ArenaKind.open, players: 1, bots: 0, size: 2, createdAt: created);
    String at(Duration d) => BattleListItem.clock(item.elapsed(created.add(d))!);

    expect(at(const Duration(seconds: 7)), '0:07');
    expect(at(const Duration(minutes: 14, seconds: 5)), '14:05');
    expect(at(const Duration(hours: 1, minutes: 2, seconds: 5)), '1:02:05');
    expect(at(const Duration(seconds: -30)), '0:00');
    expect(const BattleListItem(id: 'b', arena: ArenaKind.open, players: 1, bots: 0, size: 2).elapsed(created), isNull);
  });

  testWidgets('идёт выкладка — «Сервер будет скоро перезагружен», закончилась — пропадает (TASK-156)', (tester) async {
    await show(tester);
    expect(find.byKey(const Key('maintenanceBanner')), findsNothing);

    http.maintenance = true;
    await tester.pump(BattleListScreen.refreshInterval);
    await tester.pumpAndSettle();
    expect(find.text('Сервер будет скоро перезагружен'), findsOneWidget);
    // Список и кнопки на месте: новые бои можно начинать.
    expect(find.byKey(const ValueKey('battle-b1')), findsOneWidget);
    expect(find.byKey(const Key('createWithBots')), findsOneWidget);

    http.maintenance = false;
    await tester.pump(BattleListScreen.refreshInterval);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('maintenanceBanner')), findsNothing);
  });
}
