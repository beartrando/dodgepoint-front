import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/home/ui/home_screen.dart';
import 'package:front/features/onboarding/newcomer.dart';
import 'package:front/features/onboarding/pointing_arrow.dart';
import 'package:front/features/onboarding/tutorial.dart';
import 'package:front/features/onboarding/tutorial_panel.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/localization/locale_provider.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Онбординг Spin Sword Arena (TASK-224).
void main() {
  BattleParticipant me({double x = 0, int items = 0}) => BattleParticipant(
        profileId: 'me',
        state: ParticipantState.active,
        connected: true,
        position: Vec2(x, 0),
        velocity: Vec2.zero,
        radius: 18,
        lives: 10,
        invulnerableUntil: null,
        targetId: null,
        aim: Vec2.zero,
        swords: [BattleSwordRow(count: items)],
      );
  final start = DateTime(2026);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  Widget app(Widget home, [Locale locale = const Locale('ru')]) => MaterialApp(
        locale: locale,
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: home,
      );

  test('подсказки идут по порядку: сдвинулся, подобрал, прочитал; потом обучение кончается', () {
    final tutorial = Tutorial()..observe(me(x: 500), at(0));
    expect(tutorial.value, isNull);

    tutorial
      ..start()
      ..observe(me(items: 5), at(0))
      ..observe(me(x: 99, items: 5), at(60));
    expect(tutorial.value, TutorialStep.move);
    tutorial.observe(me(x: 100, items: 5), at(61));
    expect(tutorial.value, TutorialStep.loot);

    // Сломался меч и подобран новый — тоже подобран.
    tutorial
      ..observe(me(items: 5), at(62))
      ..observe(me(items: 3), at(63));
    expect(tutorial.value, TutorialStep.loot);
    tutorial.observe(me(items: 4), at(64));

    var now = 65;
    for (final step in [TutorialStep.kinds, TutorialStep.colors, TutorialStep.upgrade, TutorialStep.victory]) {
      expect(tutorial.value, step);
      tutorial
        ..observe(me(), at(now))
        ..observe(me(), at(now + 7));
      expect(tutorial.value, step);
      tutorial.observe(me(), at(now += 8));
    }
    expect(tutorial.value, isNull);
  });

  test('отметка о тренировке остаётся на телефоне; в Dodgepoint новичков нет', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final newcomer = Newcomer(preferences);

    expect(newcomer.state, isTrue);
    await newcomer.trainingVisited();
    expect([newcomer.state, Newcomer(preferences).state, Newcomer(null).state], [false, false, false]);
  });

  testWidgets('главный экран: новичку стрелка на «Тренировку», остальным нет', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final newcomer = Newcomer(await SharedPreferences.getInstance());
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localeProvider.overrideWith((ref) async => const Locale('ru')),
        serverStatusProvider.overrideWith((ref) => ServerStatus(probe: () async => true, hasNetwork: () async => true)),
        newcomerProvider.overrideWith((ref) => newcomer),
      ],
      child: app(const HomeScreen()),
    ));
    await tester.pump();
    await tester.pump();

    final arrow = tester.getRect(find.byType(PointingArrow));
    final button = tester.getRect(find.byKey(const Key('playTraining')));
    expect(arrow.bottom, button.top);
    expect(arrow.center.dx, closeTo(button.center.dx, 0.5));

    await newcomer.trainingVisited();
    await tester.pump();
    expect(find.byType(PointingArrow), findsNothing);
  });

  testWidgets('тренировка: стрелка на кнопке, нажал — подсказка, крестик — снова кнопка', (tester) async {
    final tutorial = Tutorial();
    addTearDown(tutorial.dispose);
    await tester.pumpWidget(app(Scaffold(body: TutorialPanel(tutorial: tutorial, pointed: true))));
    expect(find.byType(PointingArrow), findsOneWidget);

    await tester.tap(find.byKey(const Key('tutorialStart')));
    await tester.pump();
    expect(find.text('Веди пальцем слева внизу, чтобы двигаться'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tutorialSkip')));
    await tester.pump();
    expect([tutorial.value, find.byKey(const Key('tutorialStart')).evaluate().length], [null, 1]);
  });

  testWidgets('подсказки помещаются на всех языках, стоя и лёжа', (tester) async {
    for (final locale in S.delegate.supportedLocales) {
      for (final step in TutorialStep.values) {
        final tutorial = Tutorial()..value = step;
        for (final width in [336.0, 227.0]) {
          await tester.pumpWidget(app(
            // Буквы тестового шрифта квадратные — почти вдвое шире настоящих.
            MediaQuery.withClampedTextScaling(
              minScaleFactor: 0.6,
              maxScaleFactor: 0.6,
              child: Scaffold(body: Center(child: SizedBox(width: width, height: 160, child: Center(child: TutorialPanel(tutorial: tutorial, pointed: false))))),
            ),
            locale,
          ));
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$locale $step $width');
          expect(tester.getSize(find.byKey(ValueKey(step))).height, lessThan(160), reason: '$locale $step $width');
        }
        tutorial.dispose();
      }
    }
  });
}
