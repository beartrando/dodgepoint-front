import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Рисунки «мечей» (TASK-141): камень, ножницы, бумага и сами «мечи» (TASK-178). Предмет смотрит вправо, владелец — слева.
/// Ножницы и меч — во всю длину меча; камень и бумага (TASK-150) — короче, в половину длины, посередине
/// меча и не такие вытянутые. Бьёт меч по-прежнему всей длиной: это только картинка.
class SwordShape {
  static const Color woundedColor = Color(0xFFFF8A80);

  /// Радиус меча и на сколько предмет длиннее двух радиусов.
  final double r;
  final double extra;

  const SwordShape(this.r, this.extra);

  /// Толщина рукояти (точка опоры предмета на орбите).
  double get width => math.max(2.5, r * 0.45);

  /// От края у владельца до острия относительно точки меча на орбите.
  double get start => -r * 1.1;
  double get tip => r * 1.3 + extra + width / 2;
  double get length => tip - start;

  /// Камень и бумага — в половину длины меча, посередине (TASK-150).
  double get _halfFrom => start + length / 4;
  double get _halfTo => tip - length / 4;

  /// Половина высоты камня и бумаги: не такие вытянутые, как меч.
  double get _rockH => length / 2 * 0.42;
  double get _paperH => length / 2 * 0.36;

  /// Высота рисунка.
  double height(SwordSkin skin) => switch (skin) {
    SwordSkin.rock => _rockH * 2 + r * 0.1,
    SwordSkin.scissors || SwordSkin.blade => r * 1.35,
    SwordSkin.paper => _paperH * 2 + r * 0.1,
  };

  void paint(Canvas canvas, SwordSkin skin, {required bool wounded}) => switch (skin) {
    SwordSkin.rock => _rock(canvas, wounded ? woundedColor : const Color(0xFF9E9E9E)),
    SwordSkin.scissors => _scissors(canvas, wounded ? woundedColor : const Color(0xFFCFD8DC)),
    SwordSkin.paper => _paper(canvas, wounded ? woundedColor : const Color(0xFFFAFAFA)),
    SwordSkin.blade => _blade(canvas, wounded ? woundedColor : const Color(0xFFE3F2FD)),
  };

  double _x(double share) => start + length * share;

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Color _shade(Color color, double amount) =>
      Color.lerp(color, amount < 0 ? const Color(0xFF000000) : const Color(0xFFFFFFFF), amount.abs())!;

  /// Меч (TASK-178): рукоять с навершием и гарда у владельца, клинок с долом наружу.
  void _blade(Canvas canvas, Color color) {
    const gold = Color(0xFFFFC94D);
    final guard = _x(0.26);
    final point = _x(0.86);
    final h = r * 0.24;
    final blade = Path()
      ..moveTo(guard, -h)
      ..lineTo(point, -h * 0.85)
      ..lineTo(tip, 0)
      ..lineTo(point, h * 0.85)
      ..lineTo(guard, h)
      ..close();

    canvas
      ..drawPath(blade, _fill(color))
      ..drawPath(
        Path()
          ..moveTo(guard, 0)
          ..lineTo(tip, 0)
          ..lineTo(point, h * 0.85)
          ..lineTo(guard, h)
          ..close(),
        _fill(_shade(color, -0.25)),
      )
      ..drawPath(blade, _line(_shade(color, -0.55), r * 0.06))
      ..drawLine(Offset(_x(0.08), 0), Offset(guard, 0), _line(const Color(0xFF6D4C41), r * 0.2))
      ..drawCircle(Offset(_x(0.07), 0), r * 0.14, _fill(gold))
      ..drawLine(Offset(guard, -r * 0.52), Offset(guard, r * 0.52), _line(gold, r * 0.18));
  }

  /// Камень: глыба с гранями, светлым верхом и тёмным низом; в половину длины меча.
  void _rock(Canvas canvas, Color color) {
    final h = _rockH;
    final from = _halfFrom;
    final to = _halfTo;
    double x(double share) => from + (to - from) * share;

    final outline = Path()
      ..moveTo(from, h * 0.1)
      ..lineTo(x(0.06), -h * 0.7)
      ..lineTo(x(0.3), -h * 0.95)
      ..lineTo(x(0.58), -h * 0.8)
      ..lineTo(x(0.82), -h * 0.62)
      ..lineTo(to, -h * 0.05)
      ..lineTo(x(0.88), h * 0.6)
      ..lineTo(x(0.6), h * 0.9)
      ..lineTo(x(0.28), h * 0.82)
      ..lineTo(x(0.05), h * 0.62)
      ..close();

    canvas
      ..drawPath(outline, _fill(_shade(color, -0.25)))
      ..drawPath(
        Path()
          ..moveTo(x(0.06), -h * 0.7)
          ..lineTo(x(0.3), -h * 0.95)
          ..lineTo(x(0.58), -h * 0.8)
          ..lineTo(x(0.82), -h * 0.62)
          ..lineTo(x(0.7), h * 0.05)
          ..lineTo(x(0.35), h * 0.15)
          ..lineTo(x(0.1), 0)
          ..close(),
        _fill(color),
      )
      ..drawPath(
        Path()
          ..moveTo(x(0.3), -h * 0.95)
          ..lineTo(x(0.58), -h * 0.8)
          ..lineTo(x(0.42), -h * 0.45)
          ..close(),
        _fill(_shade(color, 0.35)),
      )
      ..drawPath(outline, _line(_shade(color, -0.5), r * 0.07));
  }

  /// Ножницы: кольца ручек у владельца, винт посередине, длинные лезвия наружу чуть врозь.
  void _scissors(Canvas canvas, Color color) {
    final pivot = Offset(_x(0.4), 0);
    final ring = r * 0.26;
    const handle = Color(0xFFE53935);

    for (final side in const [-1.0, 1.0]) {
      final center = Offset(_x(0.1), side * r * 0.32);

      canvas
        ..drawLine(center.translate(ring * 0.8, -side * ring * 0.2), pivot, _line(handle, r * 0.16))
        ..drawCircle(center, ring, _line(handle, r * 0.14));
      // Лезвие: от винта к острию, широкое у винта.
      canvas.drawPath(
        Path()
          ..moveTo(pivot.dx - r * 0.1, side * r * 0.06)
          ..lineTo(pivot.dx + r * 0.1, -side * r * 0.16)
          ..lineTo(tip, -side * r * 0.2)
          ..lineTo(_x(0.6), side * r * 0.02)
          ..close(),
        _fill(side < 0 ? color : _shade(color, -0.15)),
      );
    }

    canvas
      ..drawCircle(pivot, r * 0.1, _fill(const Color(0xFF455A64)))
      ..drawCircle(pivot, r * 0.04, _fill(const Color(0xFFECEFF1)));
  }

  /// Бумага: лист с загнутым уголком у острия и строчками; в половину длины меча.
  void _paper(Canvas canvas, Color color) {
    final h = _paperH;
    final fold = h * 0.6;
    final from = _halfFrom;
    final to = _halfTo;
    double x(double share) => from + (to - from) * share;

    canvas
      ..drawPath(
        Path()
          ..moveTo(from, -h)
          ..lineTo(to - fold, -h)
          ..lineTo(to, -h + fold)
          ..lineTo(to, h)
          ..lineTo(from, h)
          ..close(),
        _fill(color),
      )
      ..drawPath(
        Path()
          ..moveTo(to - fold, -h)
          ..lineTo(to - fold, -h + fold)
          ..lineTo(to, -h + fold)
          ..close(),
        _fill(_shade(color, -0.2)),
      );
    for (final y in const [-0.45, 0.0, 0.45]) {
      canvas.drawLine(
        Offset(x(0.08), y * h),
        Offset(to - fold * (y < 0 ? 1.3 : 0.5), y * h),
        _line(const Color(0xFF90A4AE), r * 0.07),
      );
    }
    canvas.drawRect(Rect.fromLTRB(from, -h, to, h), _line(_shade(color, -0.35), r * 0.05));
  }
}
