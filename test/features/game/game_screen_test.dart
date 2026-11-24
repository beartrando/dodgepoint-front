import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/entities.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/ui/game_screen.dart';
import 'package:front/features/game/ui/widgets/aim_slider.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/infrastructure/audio/app_music_controller_provider.dart';
import 'package:front/infrastructure/audio/music_controller.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class _SilentMusic implements MusicController {
  @override
  Future<void> play() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
}

void main() {
  testWidgets(
    'game screen renders; joystick, aim slider and target buttons work at once',
    (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            musicControllerProvider.overrideWithValue(_SilentMusic()),
          ],
          child: MaterialApp(
            localizationsDelegates: const [S.delegate],
            supportedLocales: S.delegate.supportedLocales,
            home: const GameScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final game = tester
          .widget<GameWidget<DodgeGame>>(find.byType(GameWidget<DodgeGame>))
          .game!;
      expect(game.session.level, 1);
      expect(find.byType(VirtualJoystick), findsOneWidget);
      expect(find.byType(AimSlider), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);

      final left = tester.getCenter(find.byType(VirtualJoystick));
      final right = tester.getCenter(find.byType(AimSlider));

      final g1 = await tester.startGesture(left, pointer: 1);
      final g2 = await tester.startGesture(right, pointer: 2);
      await g1.moveBy(const Offset(80, 0));
      await g2.moveBy(const Offset(-200, 0));
      await tester.pump();

      final input = game.controls.input;
      expect(input.move.x, closeTo(1, 1e-6));
      expect(input.aimX, closeTo(-1, 1e-6));

      final before = game.session.player.position;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(game.session.player.position.x, greaterThan(before.x));

      await g1.up();
      await g2.up();
      await tester.pump();
      expect(game.controls.input.move.length, 0);
      expect(game.controls.input.aimX, 0);
    },
  );

  testWidgets('target buttons switch to farther / nearer enemy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [musicControllerProvider.overrideWithValue(_SilentMusic())],
        child: MaterialApp(
          localizationsDelegates: const [S.delegate],
          supportedLocales: S.delegate.supportedLocales,
          home: const GameScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final game = tester
        .widget<GameWidget<DodgeGame>>(find.byType(GameWidget<DodgeGame>))
        .game!;
    final session = game.session;
    // Level 1 has a single enemy; add a farther one so switching shows.
    final first = session.enemies.single;
    final away = first.position - session.player.position;
    session.enemies.add(
      Enemy(
        id: 999,
        position: session.player.position + away * 1.5,
        direction: Vec2.zero,
        turnTimer: 100,
        fireTimer: 100,
      ),
    );

    final nearest = session.target;
    await tester.tap(find.byKey(const ValueKey('targetFarther')));
    await tester.pump(const Duration(milliseconds: 16));
    expect(session.target, isNot(same(nearest)));

    await tester.tap(find.byKey(const ValueKey('targetNearer')));
    await tester.pump(const Duration(milliseconds: 16));
    expect(session.target, same(nearest));
  });
}
