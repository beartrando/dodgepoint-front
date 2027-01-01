import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/home/ui/home_screen.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/localization/locale_provider.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// Главный экран (TASK-108): «Играть» — к списку боёв, рядом только «Тренировка».
void main() {
  var up = true;
  var network = true;

  Future<void> show(WidgetTester tester, List<String?> opened) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localeProvider.overrideWith((ref) async => const Locale('ru')),
          serverStatusProvider.overrideWith((ref) => ServerStatus(probe: () async => up, hasNetwork: () async => network)),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: const HomeScreen(),
          onGenerateRoute: (settings) {
            opened.add(settings.name);
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const Scaffold());
          },
        ),
      ),
    );
  }

  testWidgets('«Играть» открывает список боёв; кнопок «Бои» и «Без ботов» нет', (tester) async {
    final opened = <String?>[];

    await show(tester, opened);
    await tester.pumpAndSettle();

    expect(find.text('Бои'), findsNothing);
    expect(find.text('Без ботов'), findsNothing);

    for (final key in ['play', 'playTraining']) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
    expect(opened, ['/battles', '/battle/training']);
  });

  for (final (platform, shown) in [(TargetPlatform.android, true), (TargetPlatform.windows, true), (TargetPlatform.iOS, false)]) {
    testWidgets('«Закрыть игру» в меню под «Настройками»: $platform — $shown', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call.method);
        return null;
      });
      await show(tester, []);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      final close = find.textContaining('Закрыть игру');
      expect(close, shown ? findsOneWidget : findsNothing);
      if (shown) {
        expect(tester.getTopLeft(close).dy, greaterThan(tester.getTopLeft(find.textContaining('Настройки')).dy));
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(calls, contains('SystemNavigator.pop'));
      }
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('TASK-196: сервер недоступен — полоска, кнопки не нажимаются; вернулся — всё само', (tester) async {
    final opened = <String?>[];
    ElevatedButton play() => tester.widget(find.byKey(const Key('play')));

    up = false;
    await show(tester, opened);
    await tester.pump();
    await tester.pump();
    expect(find.text('Сервер недоступен, пробуем подключиться'), findsOneWidget);
    expect(play().onPressed, isNull);

    network = false;
    await tester.tap(find.byKey(const Key('serverRetry')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Нет интернета, пробуем подключиться'), findsOneWidget);

    up = network = true;
    await tester.pump(ServerStatus.interval);
    await tester.pump();
    expect(find.byKey(const Key('serverBanner')), findsNothing);
    expect(play().onPressed, isNotNull);
  });
}
