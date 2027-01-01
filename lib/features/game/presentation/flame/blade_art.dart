import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Чем бьёт (TASK-273): выпад вперёд или взмах сбоку.
enum BladeMove { thrust, slash }

/// Рука с ножом относительно взгляда бойца, в его радиусах: где кулак и куда смотрит клинок.
typedef BladePose = ({double angle, double reach, double blade});

/// Рука с ножом бойца ближнего боя (TASK-262, TASK-273): как на иконке игры — кулак цвета бойца, клинок
/// смотрит туда же, куда боец. Удар — выпад или взмах, случайно.
class BladeArt {
  /// Удар целиком: замах, удар, возврат, с. Короче паузы между ударами (0,7 с).
  static const double swing = 0.36;

  /// Нож больше на 8 % за каждое усиление, не больше чем вдвое (TASK-281).
  static double growth(int power) => math.min(2, 1 + 0.08 * power);

  static const BladePose rest = (angle: 1.0, reach: 1.16, blade: 0);

  /// Доли удара: до [_windup] — замах, до [_hit] — удар, до [_hold] — рука впереди, дальше возврат.
  static const double _windup = 0.2;
  static const double _hit = 0.45;
  static const double _hold = 0.6;

  final _steel = Paint()..color = const Color(0xFFE0E6EA);
  final _wood = Paint()..color = const Color(0xFF8D6E63);
  final _outline = Paint()..color = const Color(0xFF070D14);
  final _trail = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  /// Двумя обводками, без размытия: оно дорого, а ножей на экране бывает много.
  final _glow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  final math.Random _random;
  final Map<String, ({int strikes, double at, BladeMove move})> _seen = {};

  BladeArt([math.Random? random]) : _random = random ?? math.Random();

  /// Доля удара, 0..1; 1 — рука в покое. [time] — секунды кадров.
  double progress(BattleParticipant p, double time) {
    final last = _seen[p.profileId];
    if (last == null) {
      // Первая встреча: сколько раз ударил раньше, не важно.
      _seen[p.profileId] = (strikes: p.strikes, at: double.negativeInfinity, move: BladeMove.thrust);
    } else if (last.strikes != p.strikes) {
      _seen[p.profileId] = (strikes: p.strikes, at: time, move: BladeMove.values[_random.nextInt(BladeMove.values.length)]);
    }

    return ((time - _seen[p.profileId]!.at) * p.haste / swing).clamp(0.0, 1.0);
  }

  /// Каким был последний удар бойца.
  BladeMove? moveOf(String profileId) => _seen[profileId]?.move;

  /// Рука на доле [t] удара [move].
  static BladePose pose(BladeMove move, double t) {
    final (BladePose back, BladePose front) = switch (move) {
      BladeMove.thrust => ((angle: 0.75, reach: 0.95, blade: 0), (angle: 0.12, reach: 1.75, blade: 0)),
      BladeMove.slash => ((angle: 1.45, reach: 1.2, blade: 1.2), (angle: -0.95, reach: 1.3, blade: -1.1)),
    };

    if (t >= 1) return rest;
    if (t < _windup) return _between(rest, back, t / _windup);
    if (t < _hit) return _between(back, front, _out((t - _windup) / (_hit - _windup)));
    if (t < _hold) return front;
    return _between(front, rest, _smooth((t - _hold) / (1 - _hold)));
  }

  static BladePose _between(BladePose a, BladePose b, double t) => (
    angle: a.angle + (b.angle - a.angle) * t,
    reach: a.reach + (b.reach - a.reach) * t,
    blade: a.blade + (b.blade - a.blade) * t,
  );

  /// Рука бойца [p] в [center], глядящего на [angle]; [color] — цвет кулака, [glow] — свечение клинка.
  void paint(Canvas canvas, BattleParticipant p, Offset center, double angle, double time, Paint color, {Color? glow}) {
    final t = progress(p, time);
    final move = moveOf(p.profileId)!;
    final at = pose(move, t);
    final r = p.radius;

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle);
    if (t > _windup && t < 1) _paintTrail(canvas, move, t, at, r);
    canvas
      ..translate(math.cos(at.angle) * at.reach * r, math.sin(at.angle) * at.reach * r)
      ..rotate(at.blade);
    paintKnife(canvas, r, color, grow: growth(p.power), glow: glow);
    canvas.restore();
  }

  void _paintTrail(Canvas canvas, BladeMove move, double t, BladePose at, double r) {
    _trail.color = Color.fromRGBO(255, 255, 255, 0.6 * (1 - (t - _windup) / (1 - _windup)));

    switch (move) {
      case BladeMove.slash:
        final from = pose(move, _windup).angle;
        final to = t < _hold ? at.angle : pose(move, _hit).angle;
        canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 2), from, to - from, false, _trail..strokeWidth = r * 0.3);
      case BladeMove.thrust:
        final y = math.sin(at.angle) * at.reach * r;
        for (final side in const [-0.32, 0.32]) {
          canvas.drawLine(Offset(r * 1.1, y + side * r), Offset(r * (at.reach + 0.5), y + side * r), _trail..strokeWidth = r * 0.1);
        }
    }
  }

  /// Нож в кулаке: кулак в начале координат, клинок — вправо; [r] — радиус бойца, [grow] — во сколько раз больше сам нож,
  /// [glow] — цвет свечения клинка (TASK-297).
  void paintKnife(Canvas canvas, double r, Paint fist, {double grow = 1, Color? glow}) {
    final blade = Path()..addPolygon([Offset(r * 0.4, -r * 0.15), Offset(r * 1.1, -r * 0.15), Offset(r * 1.45, r * 0.15), Offset(r * 0.4, r * 0.15)], true);
    canvas
      ..save()
      ..scale(grow);
    if (glow != null) {
      canvas
        ..drawPath(blade, _glow..color = glow.withValues(alpha: 0.45)..strokeWidth = r * 0.55)
        ..drawPath(blade, _glow..color = glow.withValues(alpha: 0.9)..strokeWidth = r * 0.25);
    }
    canvas
      ..drawRect(Rect.fromLTRB(-r * 0.5, -r * 0.11, r * 0.4, r * 0.11), _wood)
      ..drawPath(blade, _steel)
      ..drawRect(Rect.fromLTRB(r * 0.36, -r * 0.27, r * 0.48, r * 0.27), _wood)
      ..restore()
      ..drawCircle(Offset.zero, r * 0.38, _outline)
      ..drawCircle(Offset.zero, r * 0.3, fist);
  }

  static double _out(double t) => 1 - (1 - t) * (1 - t);
  static double _smooth(double t) => t * t * (3 - 2 * t);
}
