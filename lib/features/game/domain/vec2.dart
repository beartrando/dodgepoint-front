import 'dart:math' as math;

/// Immutable 2D vector in world coordinates (x → right, y → down).
class Vec2 {
  final double x;
  final double y;

  const Vec2(this.x, this.y);

  static const zero = Vec2(0, 0);

  Vec2 operator +(Vec2 o) => Vec2(x + o.x, y + o.y);

  Vec2 operator -(Vec2 o) => Vec2(x - o.x, y - o.y);

  Vec2 operator *(double k) => Vec2(x * k, y * k);

  Vec2 operator /(double k) => Vec2(x / k, y / k);

  double get length => math.sqrt(x * x + y * y);

  double get lengthSquared => x * x + y * y;

  double distanceTo(Vec2 o) => (this - o).length;

  double distanceSquaredTo(Vec2 o) => (this - o).lengthSquared;

  /// Unit vector in the same direction, or [zero] for a zero-length vector.
  Vec2 normalized() {
    final len = length;
    return len == 0 ? zero : this / len;
  }

  /// Same direction, length limited to [max].
  Vec2 clampLength(double max) {
    final len = length;
    return len > max ? this * (max / len) : this;
  }

  Vec2 rotated(double radians) {
    final c = math.cos(radians);
    final s = math.sin(radians);
    return Vec2(x * c - y * s, x * s + y * c);
  }

  static Vec2 fromAngle(double radians) =>
      Vec2(math.cos(radians), math.sin(radians));

  static Vec2 lerp(Vec2 a, Vec2 b, double t) => a + (b - a) * t;

  @override
  bool operator ==(Object other) =>
      other is Vec2 && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Vec2(${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})';
}
