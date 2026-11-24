import 'package:front/features/game/domain/vec2.dart';

/// Motion law of a projectile.
abstract class Trajectory {
  /// Advances the trajectory by [distance] world units and returns the new
  /// position.
  Vec2 advance(double distance);

  Vec2 get position;
}

class StraightTrajectory implements Trajectory {
  final Vec2 direction;
  Vec2 _position;

  StraightTrajectory({required Vec2 start, required Vec2 direction})
    : _position = start,
      direction = direction.normalized();

  @override
  Vec2 get position => _position;

  @override
  Vec2 advance(double distance) {
    _position = _position + direction * distance;
    return _position;
  }
}

/// Quadratic Bézier from [start] through control point [control] to [end].
/// After reaching [end] the projectile keeps flying straight along the end
/// tangent.
class CurvedTrajectory implements Trajectory {
  final Vec2 start;
  final Vec2 control;
  final Vec2 end;

  /// Approximate arc length, used to keep speed roughly constant.
  final double _length;
  double _t = 0;
  Vec2 _position;
  StraightTrajectory? _tail;

  CurvedTrajectory({
    required this.start,
    required this.control,
    required this.end,
  }) : _position = start,
       _length = _approxLength(start, control, end);

  /// Builds a shot from [start] toward [target] whose end point is shifted
  /// by [lateralOffset] (screen-space: +x is right). The control point lies
  /// on the straight line to the target, so the shot leaves toward the target
  /// and bends toward the shifted point.
  factory CurvedTrajectory.aimed({
    required Vec2 start,
    required Vec2 target,
    required Vec2 lateralOffset,
  }) {
    return CurvedTrajectory(
      start: start,
      control: Vec2.lerp(start, target, 0.5),
      end: target + lateralOffset,
    );
  }

  static double _approxLength(Vec2 a, Vec2 b, Vec2 c) {
    final chord = a.distanceTo(c);
    final net = a.distanceTo(b) + b.distanceTo(c);
    return (chord + net) / 2;
  }

  @override
  Vec2 get position => _position;

  Vec2 _pointAt(double t) {
    final u = 1 - t;
    return start * (u * u) + control * (2 * u * t) + end * (t * t);
  }

  @override
  Vec2 advance(double distance) {
    final tail = _tail;
    if (tail != null) {
      return _position = tail.advance(distance);
    }

    if (_length < 1e-6) {
      _tail = StraightTrajectory(start: end, direction: end - start);
      return _position = end;
    }

    final nextT = _t + distance / _length;
    if (nextT < 1) {
      _t = nextT;
      return _position = _pointAt(_t);
    }

    // Leave the curve and continue along the tangent at the end point.
    final overshoot = (nextT - 1) * _length;
    var tangent = end - control;
    if (tangent.lengthSquared < 1e-9) tangent = end - start;
    _tail = StraightTrajectory(start: end, direction: tangent);
    _t = 1;
    return _position = _tail!.advance(overshoot);
  }
}
