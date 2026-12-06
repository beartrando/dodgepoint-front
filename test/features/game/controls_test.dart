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

    test('discrete actions are delivered one per intent', () {
      final controls = GameControls()
        ..requestTargetStep(1)
        ..requestTargetStep(1)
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
  });
}
