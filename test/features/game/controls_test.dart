import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/trajectory.dart';
import 'package:front/features/game/domain/vec2.dart';

void main() {
  group('CurvedTrajectory', () {
    test('without offset flies straight to the target', () {
      final t = CurvedTrajectory.aimed(
        start: Vec2.zero,
        target: const Vec2(0, -100),
        lateralOffset: Vec2.zero,
      );
      t.advance(50);
      expect(t.position.x, closeTo(0, 1e-9));
      expect(t.position.y, closeTo(-50, 1e-6));
    });

    test('reaches the shifted end point and continues past it', () {
      final t = CurvedTrajectory.aimed(
        start: Vec2.zero,
        target: const Vec2(0, -300),
        lateralOffset: const Vec2(100, 0),
      );
      var reached = false;
      for (var i = 0; i < 100; i++) {
        final p = t.advance(5);
        if (p.distanceTo(const Vec2(100, -300)) < 6) reached = true;
      }
      expect(reached, isTrue);
      expect(t.position.y, lessThan(-300));
      expect(t.position.x, greaterThan(100));
    });
  });
}
