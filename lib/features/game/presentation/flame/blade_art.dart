import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';

/// Клинок бойца ближнего боя (TASK-262): смотрит туда же, куда боец; при ударе — взмах.
class BladeArt {
  static const double swing = 0.22;

  final _steel = Paint()..color = const Color(0xFFE0E6EA);
  final _guard = Paint()..color = const Color(0xFF8D6E63);
  final _trail = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Map<String, ({int strikes, double at})> _seen = {};

  /// Доля взмаха, 0..1; 1 — клинок в покое. [time] — секунды кадров.
  double progress(BattleParticipant p, double time) {
    final last = _seen[p.profileId];
    // Первая встреча: сколько раз ударил раньше, не важно.
    if (last == null) _seen[p.profileId] = (strikes: p.strikes, at: double.negativeInfinity);
    if (last != null && last.strikes != p.strikes) _seen[p.profileId] = (strikes: p.strikes, at: time);

    return ((time - _seen[p.profileId]!.at) / swing).clamp(0.0, 1.0);
  }

  void paint(Canvas canvas, BattleParticipant p, Offset center, double angle, double time) {
    final t = progress(p, time);
    final r = p.radius;
    final reach = r * (t < 1 ? 1.9 : 1.55);
    // Взмах — справа налево через направление взгляда.
    final turn = t < 1 ? 1.1 - 2.2 * t : 0.45;

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle);
    if (t < 1) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: reach),
        turn,
        1.1 - turn,
        false,
        _trail
          ..color = Color.fromRGBO(255, 255, 255, 0.7 * (1 - t))
          ..strokeWidth = r * 0.35,
      );
    }
    canvas
      ..rotate(turn)
      ..drawPath(
        Path()..addPolygon([Offset(r * 0.95, -r * 0.13), Offset(reach - r * 0.2, -r * 0.13), Offset(reach, 0), Offset(reach - r * 0.2, r * 0.13), Offset(r * 0.95, r * 0.13)], true),
        _steel,
      )
      ..drawRect(Rect.fromCenter(center: Offset(r * 0.97, 0), width: r * 0.12, height: math.max(2, r * 0.5)), _guard)
      ..restore();
  }
}
