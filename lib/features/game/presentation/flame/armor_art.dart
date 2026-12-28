import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';

/// Броня стрелка (TASK-258): дуга вокруг бойца; со щитом из лутбокса она шире и цвета щита.
class ArmorArt {
  /// Толщина, ед; та же, что у сервера.
  static const double width = 6;

  /// За сколько секунд показанный угол догоняет присланный (в e раз): снимки идут 20 раз в секунду.
  static const double _tau = 0.04;

  /// Не рисовали дольше этого — угол сразу новый.
  static const double _forget = 0.5;

  static const Color _steel = Color(0xFFCFD8DC);

  final _edge = Paint()
    ..color = const Color(0xFF263238)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;
  final _plate = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width - 2;
  final Map<String, ({double angle, double time})> _shown = {};

  /// Угол, который показать в момент [time], с.
  double angleOf(BattleParticipant p, double time) {
    final last = _shown[p.profileId];
    final dt = last == null ? _forget : time - last.time;
    var angle = p.armorAngle;

    if (last != null && dt >= 0 && dt < _forget) {
      final left = math.atan2(math.sin(angle - last.angle), math.cos(angle - last.angle));
      angle = last.angle + left * (1 - math.exp(-dt / _tau));
    }
    _shown[p.profileId] = (angle: angle, time: time);

    return angle;
  }

  void paint(Canvas canvas, BattleParticipant p, Offset center, double time, {bool shielded = false}) {
    if (p.armorArc <= 0) return;

    final start = angleOf(p, time) - p.armorArc / 2;
    final rect = Rect.fromCircle(center: center, radius: p.armorRadius);

    canvas
      ..drawArc(rect, start, p.armorArc, false, _edge)
      ..drawArc(rect, start, p.armorArc, false, _plate..color = shielded ? BonusVisuals.bonus(BonusKind.shield) : _steel);
  }
}
