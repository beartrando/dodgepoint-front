import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';

/// Капканы (TASK-281) и ловушки-вспышки (TASK-290) на арене.
class ZoneArt {
  final _iron = Paint()
    ..color = const Color(0xFF90A4AE)
    ..style = PaintingStyle.stroke;
  final _teeth = Paint()..color = const Color(0xFFCFD8DC);
  final _plate = Paint()..color = const Color(0xFF455A64);

  /// Чужой капкан и ловушка-вспышка (TASK-290) заметны плохо: тень на полу.
  static const double _faint = 0.28;
  final _dim = Paint()..color = const Color.fromRGBO(0, 0, 0, _faint);
  final _mark = Paint()..style = PaintingStyle.stroke;
  final _lamp = Paint()..color = const Color(0xFFFFF59D);

  /// Капканы и вспышки. Свои и своей команды [viewer] видит ясно, остальные — еле; null — зритель без теней:
  /// ясно всё, и с яркой обводкой. За экраном [screen] — не рисуются (TASK-314): к концу боя их десятки.
  void paintTraps(Canvas canvas, BattleState state, BattleParticipant? viewer, DateTime now, Rect screen) {
    for (final zone in state.zones) {
      if (zone.kind != BonusKind.trap && zone.kind != BonusKind.reveal || !zone.until.isAfter(now)) continue;
      final at = Offset(zone.center.x, zone.center.y);
      if (!screen.inflate(zone.radius * 1.5).contains(at)) continue;
      final owner = state.participant(zone.ownerId);
      final clear = viewer == null || zone.ownerId == viewer.profileId || owner != null && viewer.isFriend(owner);
      if (!clear) canvas.saveLayer(Rect.fromCircle(center: at, radius: zone.radius * 1.2), _dim);
      if (zone.kind == BonusKind.trap) {
        _jaws(canvas, at, zone.radius);
        canvas.drawCircle(at, zone.radius * 0.35, _plate);
      } else {
        canvas
          ..drawCircle(at, zone.radius, _plate)
          ..drawCircle(at, zone.radius * 0.85, _iron..strokeWidth = zone.radius * 0.12)
          ..drawCircle(at, zone.radius * 0.4, _lamp);
      }
      if (!clear) canvas.restore();
      if (viewer == null) canvas.drawCircle(at, zone.radius * 1.3, _mark..color = BonusVisuals.bonus(zone.kind)..strokeWidth = zone.radius * 0.28);
    }
  }

  final _flash = Paint()
    ..shader = Gradient.radial(Offset.zero, 1, const [Color(0xE6FFF59D), Color(0x99FFF176), Color(0x00FFF176)], const [0, 0.5, 1]);

  /// Наступивший на вспышку: светится, пока его видят все.
  void paintRevealed(Canvas canvas, Offset center, double radius, BattleEffect reveal, DateTime now) {
    final hold = reveal.strength > 0 ? reveal.strength : 0.5;
    final left = reveal.remaining(now).clamp(0.0, hold) / hold;
    if (left <= 0) return;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius * (1.8 + 1.4 * left))
      ..drawCircle(Offset.zero, 1, _flash)
      ..restore();
  }

  /// За сколько секунд капкан захлопывается.
  static const double _snap = 0.15;

  final _alarm = Paint()
    ..shader = Gradient.radial(Offset.zero, 1, const [Color(0xB3FF1744), Color(0x80FF1744), Color(0x00FF1744)], const [0, 0.6, 1]);
  final _hotTeeth = Paint()..color = const Color(0xFFFFCDD2);
  final _hot = Paint()
    ..color = const Color(0xFFFF5252)
    ..style = PaintingStyle.stroke;
  final _timer = Paint()
    ..color = const Color(0xFFFFEB3B)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// Попавшийся (TASK-282): красные зубья захлопываются и дрожат, жёлтая дуга — сколько ещё стоять.
  void paintCaught(Canvas canvas, Offset center, double radius, BattleEffect trap, DateTime now, double time) {
    final hold = trap.strength > 0 ? trap.strength : 2.0;
    final left = trap.remaining(now).clamp(0.0, hold);
    if (left <= 0) return;
    final shut = ((hold - left) / _snap).clamp(0.0, 1.0);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius * (2.1 + 0.15 * math.sin(time * 10)))
      ..drawCircle(Offset.zero, 1, _alarm)
      ..restore();
    // Рвётся: дрожит коротко, раз в полсекунды.
    final jerk = math.sin(time * 55) * math.max(0, math.sin(time * 4 * math.pi)) * radius * 0.07 * shut;
    _jaws(canvas, center + Offset(jerk, 0), radius * lerpDouble(2.2, 1.28, shut * shut)!, iron: _hot, teeth: _hotTeeth);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius * 1.6), -math.pi / 2, 2 * math.pi * left / hold, false, _timer..strokeWidth = radius * 0.14);
  }

  void _jaws(Canvas canvas, Offset center, double r, {Paint? iron, Paint? teeth}) {
    canvas.drawCircle(center, r, (iron ?? _iron)..strokeWidth = r * 0.16);
    final path = Path();
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      Offset at(double turn, double reach) => center + Offset(math.cos(angle + turn), math.sin(angle + turn)) * r * reach;
      path.addPolygon([at(-0.14, 0.95), at(0, 0.66), at(0.14, 0.95)], true);
    }
    canvas.drawPath(path, teeth ?? _teeth);
  }
}
