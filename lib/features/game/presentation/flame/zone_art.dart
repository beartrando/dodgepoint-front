import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Капканы на арене (TASK-281).
class ZoneArt {
  final _iron = Paint()
    ..color = const Color(0xFF90A4AE)
    ..style = PaintingStyle.stroke;
  final _teeth = Paint()..color = const Color(0xFFCFD8DC);
  final _plate = Paint()..color = const Color(0xFF455A64);

  /// Капканы, которые [viewer] знает: свои и своей команды; null — зритель, видит все.
  void paintTraps(Canvas canvas, BattleState state, BattleParticipant? viewer, DateTime now) {
    for (final zone in state.zones) {
      if (zone.kind != BonusKind.trap || !zone.until.isAfter(now)) continue;
      if (viewer != null && zone.ownerId != viewer.profileId) {
        final owner = state.participant(zone.ownerId);
        if (owner == null || !viewer.isFriend(owner)) continue;
      }
      final at = Offset(zone.center.x, zone.center.y);
      _jaws(canvas, at, zone.radius);
      canvas.drawCircle(at, zone.radius * 0.35, _plate);
    }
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
