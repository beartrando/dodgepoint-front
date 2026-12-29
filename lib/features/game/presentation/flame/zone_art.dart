import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Дым и капканы на арене (TASK-281).
class ZoneArt {
  /// За сколько секунд до конца дым рассеивается.
  static const double _fade = 1;

  final _puff = Paint()
    ..shader = Gradient.radial(Offset.zero, 1, const [Color(0xFFB0BEC5), Color(0xF290A4AE), Color(0x0090A4AE)], const [0, 0.65, 1]);
  final _layer = Paint();
  final _iron = Paint()
    ..color = const Color(0xFF90A4AE)
    ..style = PaintingStyle.stroke;
  final _teeth = Paint()..color = const Color(0xFFCFD8DC);
  final _plate = Paint()..color = const Color(0xFF455A64);

  /// Клубы дыма поверх бойцов.
  void paintSmoke(Canvas canvas, BattleState state, Rect screen, DateTime now, double time) {
    for (final zone in state.zones) {
      if (zone.kind != BonusKind.smoke) continue;
      final center = Offset(zone.center.x, zone.center.y);
      final bounds = Rect.fromCircle(center: center, radius: zone.radius * 1.2);
      if (!bounds.overlaps(screen)) continue;
      final left = zone.until.difference(now).inMilliseconds / 1000;
      if (left <= 0) continue;
      canvas.saveLayer(bounds, _layer..color = Color.fromRGBO(0, 0, 0, math.min(1, left / _fade)));
      _puffAt(canvas, center, zone.radius);
      for (var i = 0; i < 9; i++) {
        final angle = i * 2 * math.pi / 9 + time * 0.15;
        final sway = 0.62 + 0.05 * math.sin(time * 0.9 + i * 1.7);
        _puffAt(canvas, center + Offset(math.cos(angle), math.sin(angle)) * zone.radius * sway, zone.radius * (0.5 + 0.05 * math.sin(time + i)));
      }
      canvas.restore();
    }
  }

  void _puffAt(Canvas canvas, Offset at, double radius) => canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(radius)
    ..drawCircle(Offset.zero, 1, _puff)
    ..restore();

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

  /// Зубья вокруг попавшегося.
  void paintCaught(Canvas canvas, Offset center, double radius) => _jaws(canvas, center, radius * 1.28);

  void _jaws(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(center, r, _iron..strokeWidth = r * 0.16);
    final teeth = Path();
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      Offset at(double turn, double reach) => center + Offset(math.cos(angle + turn), math.sin(angle + turn)) * r * reach;
      teeth.addPolygon([at(-0.14, 0.95), at(0, 0.66), at(0.14, 0.95)], true);
    }
    canvas.drawPath(teeth, _teeth);
  }
}
