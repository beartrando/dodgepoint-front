import 'dart:math' as math;
import 'dart:ui';

/// Свечение щитов в ближнем бою (TASK-291). Меняется на числах Фибоначчи — 1, 2, 3, 5, 8, 13… щитов, между ними прежнее;
/// чем больше щитов, тем шире.
class ShieldArt {
  static const _colors = [
    Color(0xFF40C4FF), // 1
    Color(0xFF00E676), // 2
    Color(0xFFFFC400), // 3
    Color(0xFFE040FB), // 5
    Color(0xFFFF6D00), // 8
    Color(0xFFFFFFFF), // 13
    Color(0xFF7C4DFF), // 21
    Color(0xFFFF4081), // 34
  ];

  /// Которое по счёту свечение у [shields] щитов, с нуля; числа Фибоначчи умножаются на [scale].
  static int level(int shields, [double scale = 1]) {
    var result = 0;
    for (var (a, b) = (2, 3); a * scale <= shields; (a, b) = (b, a + b)) {
      result++;
    }
    return result;
  }

  /// Дальше последнего цвета — по кругу.
  static Color color(int level) => _colors[level % _colors.length];

  static double reach(int level) => math.min(1.65 + 0.2 * level, 3);

  final Map<Color, Paint> _paints = {};

  Paint _paint(Color color) => _paints[color] ??= Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [color.withValues(alpha: 0.95), color.withValues(alpha: 0.75), color.withValues(alpha: 0)],
      const [0, 0.62, 1],
    );

  void paint(Canvas canvas, Offset center, double radius, int level, double time) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius * (reach(level) + 0.06 * math.sin(time * 5)))
      ..drawCircle(Offset.zero, 1, _paint(color(level)))
      ..restore();
  }
}
