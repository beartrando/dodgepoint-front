import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Вид попадания (TASK-66): красная вспышка-кольцо вокруг участника расходится и
/// гаснет, над ним всплывает «−N». Текст стоит ровно при вращении камеры и читается
/// при любом зуме (размер — в пикселях экрана, как у ника).
class DamagePainter {
  static const Color color = Color(0xFFFF5252);
  static const double screenFontSize = 15;

  /// Насколько текст поднимается за время жизни метки, пикселей экрана.
  static const double screenRise = 26;

  final Map<int, TextPainter> _cache = {};
  final Paint _ring = Paint()
    ..style = PaintingStyle.stroke
    ..color = color;

  /// [progress] 0..1 — доля жизни метки; [radius] — радиус участника (мир).
  void paint(Canvas canvas, Offset center, double radius, int amount, double progress, double angle, double zoom) {
    if (zoom <= 0) return;
    final fade = 1 - progress;

    // Кольцо: от края участника наружу, тоньше и прозрачнее к концу.
    _ring
      ..strokeWidth = (3 / zoom) * fade + 0.5 / zoom
      ..color = color.withValues(alpha: 0.85 * fade);
    canvas.drawCircle(center, radius * (1 + 0.6 * progress), _ring);

    final scale = 1 / zoom;
    final painter = _cache.putIfAbsent(amount, () => _layout(amount));
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..translate(0, -radius - (4 + screenRise * progress) * scale)
      ..scale(scale);
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, fade));
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height));
    canvas
      ..restore()
      ..restore();
  }

  TextPainter _layout(int amount) => TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: '−$amount',
      style: const TextStyle(
        fontSize: screenFontSize,
        fontWeight: FontWeight.w800,
        color: color,
        shadows: [ui.Shadow(color: Color(0xCC000000), blurRadius: 2)],
      ),
    ),
  )..layout();
}
