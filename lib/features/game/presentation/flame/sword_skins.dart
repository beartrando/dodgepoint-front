import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Рисунки «мечей» (TASK-141): руки из игры «камень, ножницы, бумага» (TASK-193) и сами «мечи» (TASK-178).
/// Рисунок смотрит вправо, владелец — слева: рука тянется от него. Меч — во всю длину; рука короче (TASK-150),
/// посередине. Бьёт меч по-прежнему всей длиной: это только картинка.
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

  /// Размер руки: половина длины меча. Все размеры рук — в его долях.
  double get _hand => length / 2;

  /// Высота рисунка.
  double height(SwordSkin skin) => switch (skin) {
    SwordSkin.rock => _hand * 1.0,
    SwordSkin.scissors => _hand * 1.04,
    SwordSkin.paper => _hand * 1.16,
    SwordSkin.blade => r * 1.35,
  };

  /// Границы рисунка относительно точки меча. Рука — посередине длины и вдвое короче неё.
  Rect bounds(SwordSkin skin) {
    final half = height(skin) / 2;
    final middle = start + length / 2;

    return skin == SwordSkin.blade
        ? Rect.fromLTRB(start, -half, tip + width / 2, half)
        : Rect.fromLTRB(middle - _hand * 0.76, -half, middle + _hand * 0.73, half);
  }

  /// [power] — цвет руки (TASK-216); меч от него не меняется.
  void paint(Canvas canvas, SwordSkin skin, {required HandPower power, required bool wounded}) => switch (skin) {
    SwordSkin.rock => _fist(canvas, accent(skin, power), wounded),
    SwordSkin.scissors => _twoFingers(canvas, accent(skin, power), wounded),
    SwordSkin.paper => _palm(canvas, accent(skin, power), wounded),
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

  /// Цвет руки — сила против смотрящего (TASK-216, 222): своя и равная — синяя, вдвое слабее — зелёная,
  /// вдвое сильнее — фиолетовая; для игрока на мечах все руки серые; у «мечей» — всегда золото. Вид руки виден по форме. Красный занят: это рана.
  static Color accent(SwordSkin skin, HandPower power) => skin == SwordSkin.blade
      ? const Color(0xFFFFC94D)
      : switch (power) {
          HandPower.weaker => const Color(0xFF66D96A),
          HandPower.equal => const Color(0xFF42A5F5),
          HandPower.stronger => const Color(0xFFB967FF),
          HandPower.minor => const Color(0xFF9AA3AD),
        };

  static const Color _ink = Color(0xFF3E2723);
  static const Color _wound = Color(0xFFE53935);

  /// Рука из [parts] — отрезков с закруглёнными концами (от, до, толщина), x от запястья наружу,
  /// y поперёк, в долях [_hand]. Общий контур вокруг всей руки, складки [creases] поверх.
  /// Рука целиком одного цвета: в дальних рядах руки мелкие, а цвет виден. Раненая — с красным
  /// контуром и манжетой: вид остаётся понятен.
  void _drawHand(
    Canvas canvas,
    Color color,
    bool wounded, {
    required double shift,
    required List<(Offset, Offset, double)> parts,
    List<(Offset, Offset)> creases = const [],
  }) {
    final h = _hand;
    final left = start + length / 2 - h * shift;
    Offset at(Offset p) => Offset(left + p.dx * h, p.dy * h);
    final sleeve = Rect.fromLTRB(at(Offset.zero).dx, -h * 0.25, at(const Offset(0.17, 0)).dx, h * 0.25);
    final outline = h * (wounded ? 0.09 : 0.05);
    final ink = wounded ? _wound : _ink;

    for (final (from, to, width) in parts) {
      canvas.drawLine(at(from), at(to), _line(ink, width * h + outline * 2));
    }
    canvas.drawRect(sleeve.inflate(outline), _fill(ink));
    for (final (from, to, width) in parts) {
      canvas.drawLine(at(from), at(to), _line(color, width * h));
    }
    for (final (from, to) in creases) {
      canvas.drawLine(at(from), at(to), _line(_shade(color, -0.45), h * 0.045));
    }
    canvas.drawRect(sleeve, _fill(wounded ? _wound : _shade(color, -0.35)));
  }

  /// Камень — кулак: четыре сжатых пальца, большой палец поверх.
  void _fist(Canvas canvas, Color color, bool wounded) => _drawHand(
    canvas,
    color,
    wounded,
    shift: 0.5,
    parts: const [
      (Offset(0.36, -0.1), Offset(0.36, 0.1), 0.5),
      (Offset(0.5, -0.3), Offset(0.84, -0.3), 0.2),
      (Offset(0.5, -0.1), Offset(0.89, -0.1), 0.21),
      (Offset(0.5, 0.1), Offset(0.88, 0.1), 0.21),
      (Offset(0.5, 0.3), Offset(0.82, 0.3), 0.2),
    ],
    creases: const [
      (Offset(0.62, -0.2), Offset(0.95, -0.2)),
      (Offset(0.62, 0), Offset(0.97, 0)),
      (Offset(0.62, 0.2), Offset(0.94, 0.2)),
      (Offset(0.3, 0.24), Offset(0.54, 0.12)),
      (Offset(0.54, 0.12), Offset(0.56, -0.18)),
    ],
  );

  /// Ножницы — указательный и средний пальцы врозь, остальные сжаты.
  void _twoFingers(Canvas canvas, Color color, bool wounded) => _drawHand(
    canvas,
    color,
    wounded,
    shift: 0.65,
    parts: const [
      (Offset(0.38, -0.08), Offset(0.38, 0.08), 0.46),
      (Offset(0.5, -0.12), Offset(1.18, -0.33), 0.19),
      (Offset(0.5, 0.06), Offset(1.18, 0.29), 0.19),
    ],
    creases: const [
      (Offset(0.3, 0.2), Offset(0.52, 0.06)),
      (Offset(0.52, 0.06), Offset(0.44, -0.08)),
    ],
  );

  /// Бумага — раскрытая ладонь: пять пальцев.
  void _palm(Canvas canvas, Color color, bool wounded) => _drawHand(
    canvas,
    color,
    wounded,
    shift: 0.55,
    parts: const [
      (Offset(0.38, -0.08), Offset(0.38, 0.1), 0.46),
      (Offset(0.32, -0.18), Offset(0.6, -0.4), 0.16),
      (Offset(0.5, -0.17), Offset(0.96, -0.23), 0.155),
      (Offset(0.5, -0.03), Offset(1.04, -0.03), 0.155),
      (Offset(0.5, 0.12), Offset(1, 0.17), 0.155),
      (Offset(0.46, 0.25), Offset(0.88, 0.37), 0.145),
    ],
    creases: const [(Offset(0.3, 0.02), Offset(0.46, 0.14))],
  );
}
