import 'package:flutter/painting.dart';

/// Подписи с расстоянием у указателей. До десятков: не мельтешат и берутся готовыми.
class DistanceLabels {
  final Map<int, TextPainter> _labels = {};

  TextPainter of(double distance) {
    final value = (distance / 10).round() * 10;

    return _labels[value] ??= TextPainter(
      text: TextSpan(
        text: '$value',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Color(0xFF000000), blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  void dispose() {
    for (final label in _labels.values) {
      label.dispose();
    }
    _labels.clear();
  }
}
