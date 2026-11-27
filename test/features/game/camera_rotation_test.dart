import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

void main() {
  group('CameraRotation', () {
    test('puts the target straight above the player on screen', () {
      const me = Vec2(100, 100);
      for (final target in const [Vec2(100, 0), Vec2(300, 100), Vec2(100, 400), Vec2(-50, 250), Vec2(170, 20)]) {
        final angle = CameraRotation.targetUpAngle(me, target)!;
        final screen = CameraRotation.worldToScreen(target - me, angle);

        expect(screen.x, closeTo(0, 1e-9), reason: '$target');
        expect(screen.y, lessThan(0), reason: '$target');
      }
    });

    test('has no angle when the target is on the player', () {
      expect(CameraRotation.targetUpAngle(const Vec2(5, 5), const Vec2(5, 5)), isNull);
    });

    test('screen and world conversions are inverse', () {
      const v = Vec2(0.3, -0.7);
      final back = CameraRotation.worldToScreen(CameraRotation.screenToWorld(v, 1.234), 1.234);

      expect(back.x, closeTo(v.x, 1e-9));
      expect(back.y, closeTo(v.y, 1e-9));
    });

    test('smooths along the shortest arc and converges', () {
      // От 170° к −170°: кратчайший путь — через 180°, а не назад через 0.
      final from = 170 * math.pi / 180;
      final to = -170 * math.pi / 180;
      final step = CameraRotation.smooth(from, to, 0.016, 0.08);

      expect(step.abs(), greaterThan(from));

      var a = from;
      for (var i = 0; i < 60; i++) {
        a = CameraRotation.smooth(a, to, 1 / 60, 0.08);
      }
      expect(CameraRotation.normalize(a - to).abs(), lessThan(1e-3));
    });
  });
}
