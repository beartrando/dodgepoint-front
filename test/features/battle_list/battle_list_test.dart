import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/battle_list/ui/arena_icon.dart';
import 'package:front/features/battle_list/ui/battle_list_screen.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/api/battle_client_provider.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class _FakeHttp implements AuthorizedHttpClient {
  final List<Object?> queries = [];

  static const _public =
      '{"items":[{"battleId":"b1","arena":"ARENA_COLUMN","players":2,"bots":8,"size":20},'
      '{"battleId":"full","players":2,"size":2}]}';
  static const _private = '{"items":[{"battleId":"p1","bots":6,"size":8,"private":true}]}';

  @override
  dynamic noSuchMethod(Invocation invocation) {
    expect(invocation.positionalArguments.first, '/battle/list');
    final query = invocation.namedArguments[#query] as Map;
    queries.add(query);
    return Future.value(HttpResponse(statusCode: 200, body: query['private'] == '1' ? _private : _public));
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

    expect(find.text('Арена с колонной'), findsOneWidget);
    // TASK-108: у каждого боя — карта его арены.
    expect(tester.widgetList<ArenaIcon>(find.byType(ArenaIcon)).map((i) => i.hasColumn), [true, false]);
    expect(find.text('Игроков: 2 · ботов: 8 · мест: 20'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('join-full'))).onPressed, isNull);

    await tapAndBack(tester, const ValueKey('watch-b1'));
    await tapAndBack(tester, const ValueKey('join-b1'));
    await tapAndBack(tester, const Key('createWithBots'));
    await tapAndBack(tester, const Key('createNoBots'));

    expect(opened, [
      ('/battle/watch', 'b1'),
      ('/battle/join', 'b1'),
      ('/battle/create', null),
      ('/battle/create-no-bots', null),
    ]);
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

    await secret();
    expect(find.byKey(const ValueKey('join-b1')), findsOneWidget);
  });
}
