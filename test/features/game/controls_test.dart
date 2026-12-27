import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';

void main() {
  group('GameControls', () {
    test('combines stick and keyboard, clamps to unit length', () {
      final controls = GameControls()
        ..leftStick = const Vec2(1, 0)
        ..keyboardMove = const Vec2(0, 1);

      expect(controls.takeIntent().move.length, closeTo(1, 1e-9));
    });

    test('moves relative to the screen when the world is rotated', () {
      // Камера повёрнута на +90°: цель справа в мире, но на экране она вверху.
      final controls = GameControls()..cameraAngle = () => math.pi / 2;
      controls.leftStick = const Vec2(0, -1);

      final move = controls.takeIntent().move;

      // «Вверх» на экране = к цели = +X мира.
      expect(move.x, closeTo(1, 1e-9));
      expect(move.y, closeTo(0, 1e-9));
    });

    test(
      'фокус ушёл — движение и обзор с клавиатуры сброшены, джойстики остаются',
      () {
        final controls = GameControls(nowMs: () => 0)
          ..swordsman = (() => true)
          ..keyboardMove = const Vec2(1, 0)
          ..keyboardAim = const Vec2(1, 0)
          ..leftStick = const Vec2(0, 1)
          ..rightStick = const Vec2(0, -1);

        controls.releaseKeyboard();
        final intent = controls.takeIntent();

        expect([intent.move.x, intent.move.y], [0, 1]);
        expect(controls.viewShift, const Vec2(0, -1));
      },
    );

    test(
      'стрелки — сдвиг обзора мечника, плавно: упор за 0.6 с, отпустил — в центр за 0.2 с (DODGEPOINT-38)',
      () {
        var now = 0;
        final controls = GameControls(nowMs: () => now)
          ..swordsman = (() => true)
          ..keyboardAim = const Vec2(-1, 0);

        now = 300;
        expect(controls.viewShift.x, closeTo(-0.5, 1e-9));
        now = 800;
        expect(controls.viewShift.x, -1);

        controls.keyboardAim = Vec2.zero;
        now = 900;
        expect(controls.viewShift.x, closeTo(-0.5, 1e-9));
        now = 1000;
        expect(controls.viewShift, Vec2.zero);
      },
    );

    test(
      'TASK-248: кнопка зажата — в каждом намерении, нажатие — в одном и сразу',
      () {
        var sent = 0;
        final controls = GameControls()..onPick = () => sent++;

        controls
          ..fireHeld = true
          ..tapFire();
        expect(sent, 1);

        final first = controls.takeIntent();
        expect(
          [first.fireHeld, first.fireTap, first.isIdle],
          [true, true, false],
        );

        final second = controls.takeIntent();
        expect(
          [second.fireHeld, second.fireTap, second.isIdle],
          [true, false, false],
        );

        controls.fireHeld = false;
        expect(controls.takeIntent().isIdle, isTrue);
      },
    );

    test(
      'TASK-248: пробел — та же кнопка; фокус ушёл — отпущена, экранная остаётся; мечник не стреляет',
      () {
        final controls = GameControls()..keyboardFire = true;
        expect(controls.takeIntent().fireHeld, isTrue);

        controls.releaseKeyboard();
        expect(controls.takeIntent().fireHeld, isFalse);

        controls
          ..fireHeld = true
          ..releaseKeyboard();
        expect(controls.takeIntent().fireHeld, isTrue);

        controls
          ..swordsman = (() => true)
          ..tapFire();
        expect(controls.takeIntent().isIdle, isTrue);
      },
    );

    test(
      'разовых действий нет: без ввода намерение пустое; сброс отпускает кнопку выстрела',
      () {
        final controls = GameControls();

        expect(controls.takeIntent().isIdle, isTrue);

        controls
          ..fireHeld = true
          ..tapFire()
          ..reset();

        expect(controls.takeIntent().isIdle, isTrue);
      },
    );
    test(
      'DODGEPOINT-38: тап «взять» — в ближайшем намерении один раз, сразу зовёт onPick; сброс снимает',
      () {
        var picks = 0;
        final controls = GameControls()..onPick = () => picks++;

        controls.requestPick();

        expect(picks, 1);
        expect(controls.takeIntent().pick, isTrue);
        expect(controls.takeIntent().pick, isFalse);

        controls.requestPick();
        controls.reset();

        expect(controls.takeIntent().isIdle, isTrue);
      },
    );
  });
}
