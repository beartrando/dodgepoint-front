import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_intent.dart';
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

    test('фокус ушёл — движение и прицел с клавиатуры сброшены, джойстик и выстрел остаются', () {
      final controls = GameControls()
        ..keyboardMove = const Vec2(1, 0)
        ..keyboardAim = 1
        ..leftStick = const Vec2(0, 1);
      controls.requestFire();

      controls.releaseKeyboard();
      final intent = controls.takeIntent();

      expect([intent.move.x, intent.move.y], [0, 1]);
      expect(intent.aimX, 0);
      expect(intent.fire, isTrue);
    });

    test('discrete actions are delivered one per intent', () {
      final controls = GameControls()
        ..requestNextTarget()
        ..requestNextTarget()
        ..requestFire();

      final first = controls.takeIntent();
      final second = controls.takeIntent();
      final third = controls.takeIntent();

      expect(first.switchTarget, TargetSwitch.next);
      expect(first.fire, isTrue);
      expect(second.switchTarget, TargetSwitch.next);
      expect(second.fire, isFalse);
      expect(third.isIdle, isTrue);
    });

    test('ближайшая цель: отдельное действие, повторные нажатия — одно (DODGEPOINT-26)', () {
      final controls = GameControls()
        ..requestNearestTarget()
        ..requestNearestTarget();

      expect(controls.takeIntent().switchTarget, TargetSwitch.nearest);
      expect(controls.takeIntent().isIdle, isTrue);
    });

    test('ближайшая цель отменяет накопленные шаги «дальше», следующие шаги — после неё', () {
      final controls = GameControls()
        ..requestNextTarget()
        ..requestNextTarget()
        ..requestNearestTarget()
        ..requestNextTarget();

      expect(controls.takeIntent().switchTarget, TargetSwitch.nearest);
      expect(controls.takeIntent().switchTarget, TargetSwitch.next);
      expect(controls.takeIntent().isIdle, isTrue);
    });

    test('сброс управления снимает и ближайшую цель', () {
      final controls = GameControls()..requestNearestTarget();

      controls.reset();

      expect(controls.takeIntent().isIdle, isTrue);
    });
  });
}
