import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/presentation/flame/loot_art.dart';

/// Свечение щитов в ближнем бою (TASK-291). Цвета — по шкале лута (TASK-302): серый, зелёный, синий, фиолетовый, белый;
/// границы — 2, 3, 5 и 8 щитов, умноженные на коэффициент. Чем больше щитов, тем шире.
class ShieldArt {
  static Color color(int shields, [double scale = 1]) => LootArt.rankColor(shields, scale);

  /// Радиус свечения в радиусах бойца.
  static double reach(int shields, [double scale = 1]) =>
      1.65 + 0.25 * const [2, 3, 5, 8].where((border) => shields > border * scale).length;

  final Map<Color, Paint> _paints = {};

  Paint _paint(Color color) => _paints[color] ??= Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [color.withValues(alpha: 0.95), color.withValues(alpha: 0.75), color.withValues(alpha: 0)],
      const [0, 0.62, 1],
    );

  void paint(Canvas canvas, Offset center, double radius, int shields, double scale, double time) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius * (reach(shields, scale) + 0.06 * math.sin(time * 5)))
      ..drawCircle(Offset.zero, 1, _paint(color(shields, scale)))
      ..restore();
  }
}
