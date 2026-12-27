import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/presentation/flame/loot_art.dart';

/// Свечение усиленного снаряда и луча (TASK-239): цвета — как у групп лутбоксов,
/// границы урона — 25, 50, 75, 125, 200 (TASK-246). Чем больше урон, тем ярче.
abstract final class ShotGlow {
  /// До такого урона свечения нет.
  static const int plain = 25;

  /// Яркость, 0..1.
  static double strength(int damage) => damage > plain ? 1 - math.pow(damage / plain, -0.6) * 0.65 : 0;

  static Color color(int damage) => LootArt.rankColor(damage, plain);

  static final _paint = Paint();
  static final _line = Paint()..strokeCap = StrokeCap.round;

  /// Под шариком: широкое слабое пятно и узкое яркое.
  static void ball(Canvas canvas, Offset center, double radius, int damage) {
    if (damage <= plain) return;
    final glow = strength(damage);
    final tint = color(damage);

    canvas
      ..drawCircle(center, radius * (2 + 1.5 * glow), _paint..color = tint.withValues(alpha: 0.35 * glow))
      ..drawCircle(center, radius * (1.4 + 0.6 * glow), _paint..color = tint.withValues(alpha: 0.9 * glow));
  }

  /// Под лучом; [fade] — луч гаснет, 0..1.
  static void beam(Canvas canvas, Offset from, Offset to, double width, int damage, double fade) {
    if (damage <= plain) return;
    final glow = strength(damage);
    final tint = color(damage);

    canvas
      ..drawLine(from, to, _line..color = tint.withValues(alpha: 0.35 * glow * fade)..strokeWidth = width * (4 + 3 * glow))
      ..drawLine(from, to, _line..color = tint.withValues(alpha: 0.9 * glow * fade)..strokeWidth = width * (2 + 1.2 * glow));
  }
}
