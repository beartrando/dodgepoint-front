import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Рисунки мечей (TASK-125). Меч смотрит вправо, владелец — слева, вращение — вниз (по часовой).
/// Все виды одной длины: бьют они одинаково.
class SwordShape {
  static const Color wholeColor = Color(0xFFE0F2F1);
  static const Color woundedColor = Color(0xFFFF8A80);
  static const Color _gold = Color(0xFFFFC94D);
  static const Color _ridge = Color(0x66607D8B);

  /// Радиус меча и на сколько клинок длиннее двух радиусов.
  final double r;
  final double extra;

  const SwordShape(this.r, this.extra);

  /// Толщина клинка обычного меча.
  double get width => math.max(2.5, r * 0.45);

  /// От навершия до острия относительно точки меча на орбите.
  double get start => -r * 1.1;
  double get tip => r * 1.3 + extra + width / 2;
  double get length => tip - start;

  /// Высота рисунка.
  double height(SwordSkin skin) => switch (skin) {
    SwordSkin.sword => r * 1.2 + math.max(2, r * 0.3),
    SwordSkin.saw => r * 1.6,
    SwordSkin.dagger => r * 1.5,
    SwordSkin.cat => r * 1.9,
  };

  void paint(Canvas canvas, SwordSkin skin, {required bool wounded}) =>
      switch (skin) {
        SwordSkin.sword => _sword(canvas, wounded ? woundedColor : wholeColor),
        SwordSkin.saw => _saw(
          canvas,
          wounded ? woundedColor : const Color(0xFFB0BEC5),
        ),
        SwordSkin.dagger => _dagger(
          canvas,
          wounded ? woundedColor : const Color(0xFFCFD8DC),
        ),
        SwordSkin.cat => _cat(
          canvas,
          wounded ? const Color(0xFFFF6E63) : const Color(0xFFF6A04D),
        ),
      };

  double _x(double share) => start + length * share;

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  /// Как на иконке игры (TASK-124): навершие, рукоять, гарда, сужающийся к острию клинок.
  void _sword(Canvas canvas, Color color) {
    final guard = _x(0.2);
    final point = math.min(width * 2, (tip - guard) * 0.4);

    canvas
      ..drawLine(
        Offset(start, 0),
        Offset(guard, 0),
        _line(const Color(0xFF8D5A3B), width * 0.7)..strokeCap = StrokeCap.butt,
      )
      ..drawPath(
        Path()
          ..moveTo(guard, -width / 2)
          ..lineTo(tip - point, -width / 2)
          ..lineTo(tip, 0)
          ..lineTo(tip - point, width / 2)
          ..lineTo(guard, width / 2)
          ..close(),
        _fill(color),
      )
      ..drawLine(
        Offset(guard, 0),
        Offset(tip - point * 0.6, 0),
        _line(_ridge, width * 0.16),
      )
      ..drawLine(
        Offset(guard, -r * 0.6),
        Offset(guard, r * 0.6),
        _line(_gold, math.max(2, r * 0.3)),
      )
      ..drawCircle(Offset(start, 0), width * 0.5, _fill(_gold));
  }

  /// Полотно пилы: спинка гладкая, по ходу вращения — крупные зубья с наклоном к острию.
  void _saw(Canvas canvas, Color color) {
    const teeth = 6;
    final back = -r * 0.4;
    final root = r * 0.2;
    final edge = r * 0.72;
    final step = length / teeth;
    final blade = Path()
      ..moveTo(start, back)
      ..lineTo(_x(0.93), back * 0.55)
      ..lineTo(tip, root * 0.4);

    for (var i = teeth - 1; i >= 0; i--) {
      blade
        ..lineTo(start + step * (i + 0.85), edge)
        ..lineTo(start + step * i, root);
    }

    canvas
      ..drawPath(blade..close(), _fill(color))
      ..drawLine(
        Offset(_x(0.04), back * 0.45),
        Offset(_x(0.9), back * 0.2),
        _line(const Color(0xFFEF6C00), r * 0.12),
      );
    for (final x in const [0.2, 0.5, 0.8]) {
      canvas.drawCircle(
        Offset(_x(x), -r * 0.02),
        r * 0.09,
        _fill(const Color(0xFF455A64)),
      );
    }
  }

  /// Кинжал: длинная тёмная рукоять с рубином, загнутая гарда, широкий клинок листом.
  void _dagger(Canvas canvas, Color color) {
    final guard = _x(0.34);
    final belly = _x(0.55);
    final half = r * 0.42;

    canvas..drawLine(
      Offset(start, 0),
      Offset(guard, 0),
      _line(const Color(0xFF37304F), width * 0.95)..strokeCap = StrokeCap.butt,
    );
    for (final x in const [0.1, 0.17, 0.24]) {
      canvas.drawLine(
        Offset(_x(x), -width * 0.45),
        Offset(_x(x + 0.02), width * 0.45),
        _line(_gold, width * 0.16),
      );
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(guard, -half * 0.6)
          ..quadraticBezierTo(belly, -half * 1.5, tip, 0)
          ..quadraticBezierTo(belly, half * 1.5, guard, half * 0.6)
          ..close(),
        _fill(color),
      )
      ..drawLine(
        Offset(guard, 0),
        Offset(_x(0.85), 0),
        _line(_ridge, width * 0.2),
      )
      ..drawPath(
        Path()
          ..moveTo(guard + r * 0.25, -r * 0.6)
          ..quadraticBezierTo(guard - r * 0.25, 0, guard + r * 0.25, r * 0.6),
        _line(_gold, r * 0.22),
      )
      ..drawCircle(Offset(start, 0), width * 0.5, _fill(_gold))
      ..drawCircle(
        Offset(start, 0),
        width * 0.28,
        _fill(const Color(0xFFE53935)),
      );
  }

  /// Кошка, раскрученная за хвост: хвост к владельцу, лапы врозь, голова наружу.
  void _cat(Canvas canvas, Color color) {
    final dark = Color.lerp(color, const Color(0xFF5D2E0C), 0.45)!;
    const light = Color(0xFFFFF3E0);
    const ink = Color(0xFF2B1B12);
    final rear = _x(0.42);
    final neck = _x(0.83);
    final head = Offset(tip - r * 0.52, 0);
    final body = Rect.fromLTRB(
      rear - r * 0.1,
      -r * 0.4,
      neck + r * 0.15,
      r * 0.4,
    );
    final limb = _line(color, r * 0.24);
    final paw = _fill(light);

    canvas.drawPath(
      Path()
        ..moveTo(start, 0)
        ..cubicTo(_x(0.15), -r * 0.22, _x(0.28), r * 0.22, rear + r * 0.1, 0),
      _line(color, r * 0.22),
    );
    for (final x in const [0.12, 0.22, 0.32]) {
      canvas.drawLine(
        Offset(_x(x), -r * 0.13),
        Offset(_x(x), r * 0.13),
        _line(dark, r * 0.1),
      );
    }

    for (final side in const [-1.0, 1.0]) {
      final hind = Offset(rear - r * 0.25, side * r * 0.72);
      final fore = Offset(neck + r * 0.12, side * r * 0.76);

      canvas
        ..drawLine(Offset(rear + r * 0.3, side * r * 0.25), hind, limb)
        ..drawLine(Offset(neck - r * 0.25, side * r * 0.25), fore, limb)
        ..drawCircle(hind, r * 0.14, paw)
        ..drawCircle(fore, r * 0.14, paw);
    }

    canvas.drawOval(body, _fill(color));
    for (final x in const [0.5, 0.58, 0.66]) {
      canvas.drawLine(
        Offset(_x(x), -r * 0.3),
        Offset(_x(x), r * 0.3),
        _line(dark, r * 0.11),
      );
    }

    // Уши — к владельцу, мордочка — наружу: кошка летит головой вперёд.
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(head.dx - r * 0.05, side * r * 0.48)
            ..lineTo(head.dx - r * 0.55, side * r * 0.66)
            ..lineTo(head.dx - r * 0.42, side * r * 0.15)
            ..close(),
          _fill(color),
        )
        ..drawPath(
          Path()
            ..moveTo(head.dx - r * 0.17, side * r * 0.44)
            ..lineTo(head.dx - r * 0.45, side * r * 0.56)
            ..lineTo(head.dx - r * 0.38, side * r * 0.27)
            ..close(),
          _fill(const Color(0xFFF48FB1)),
        );
    }
    canvas
      ..drawCircle(head, r * 0.48, _fill(color))
      ..drawOval(
        Rect.fromCenter(
          center: head.translate(r * 0.24, 0),
          width: r * 0.32,
          height: r * 0.46,
        ),
        paw,
      );
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawCircle(head.translate(-r * 0.02, side * r * 0.2), r * 0.13, paw)
        ..drawCircle(
          head.translate(r * 0.02, side * r * 0.2),
          r * 0.07,
          _fill(ink),
        );
    }
    canvas
      ..drawCircle(
        head.translate(r * 0.2, 0),
        r * 0.06,
        _fill(const Color(0xFFEC407A)),
      )
      ..drawCircle(head.translate(r * 0.33, 0), r * 0.07, _fill(ink));
  }
}
