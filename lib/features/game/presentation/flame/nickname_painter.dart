import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Подпись ника под кружком участника на canvas Flame (DODGEPOINT-20).
/// Размер шрифта задаётся в пикселях экрана и пересчитывается по зуму камеры,
/// чтобы ник читался при любом масштабе; текст поворачивается вместе с
/// аватаркой и стоит ровно при вращении камеры. Раскладка текста кэшируется.
class NicknamePainter {
  /// Размер шрифта на экране, логические пиксели.
  static const double screenFontSize = 11;

  /// Отступ подписи от края кружка на экране, логические пиксели.
  static const double screenGap = 2;

  /// Ширина подписи на экране, дальше — «…».
  static const double screenMaxWidth = 96;

  final Map<String, TextPainter> _cache = {};

  /// Рисует [nickname] под кругом [center]/[radius] (мировые единицы). [zoom] —
  /// масштаб камеры (пикселей на единицу мира), [angle] — поворот как у аватарки.
  /// Без ника ничего не рисует и возвращает false.
  bool paint(
    Canvas canvas,
    String? nickname,
    Offset center,
    double radius,
    double angle,
    double zoom,
    Color color,
  ) {
    if (nickname == null || nickname.isEmpty || zoom <= 0) return false;

    final scale = 1 / zoom;
    final painter = _cache.putIfAbsent('$nickname|${color.toARGB32()}', () => _layout(nickname, color));

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..translate(0, radius + screenGap * scale)
      ..scale(scale);
    painter.paint(canvas, Offset(-painter.width / 2, 0));
    canvas.restore();
    return true;
  }

  TextPainter _layout(String nickname, Color color) {
    return TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
      text: TextSpan(
        text: nickname,
        style: TextStyle(
          fontSize: screenFontSize,
          fontWeight: FontWeight.w600,
          color: color,
          shadows: const [ui.Shadow(color: Color(0xCC000000), blurRadius: 2)],
        ),
      ),
    )..layout(maxWidth: screenMaxWidth);
  }
}
