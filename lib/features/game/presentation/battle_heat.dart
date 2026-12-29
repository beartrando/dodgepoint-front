import 'dart:math' as math;

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';

/// Насколько горячо бойцу (TASK-279) — под это играет адаптивная музыка.
/// Считается только по тому, что боец видит: невидимого врага музыка не выдаёт.
class BattleHeat {
  /// Враг рядом — схватка; на виду — тревога, ед.
  static const double close = 360;
  static const double visible = 600;

  /// Сближаемся (TASK-285): расстояние — каким оно станет через столько секунд. Музыке нужно время разойтись,
  /// к столкновению она уже в полную силу. Дальше [far] не в счёт; в ближнем бою дальше [visible] врага не видно.
  static const double ahead = 2;
  static const double far = 900;

  /// Чужой снаряд ближе этого и летит к бойцу, ед.
  static const double shot = 200;

  /// Сколько помнится удар и сколько держится накал, когда всё стихло.
  static const Duration hitMemory = Duration(seconds: 6);
  static const Duration hold = Duration(seconds: 4);

  /// Последние секунды боя на время.
  static const int finale = 30000;

  Heat _heat = Heat.calm;
  DateTime? _heatAt;
  String? _id;
  double _lives = 0;
  double _best = 0;
  int _strikes = 0;
  DateTime? _hitAt;

  Heat observe(BattleState state, BattleParticipant? me, DateTime now) {
    if (me == null || !me.isActive || state.isDown(me) || state.isTerminal) {
      _hitAt = null;
      _lives = 0;
      return _heat = Heat.calm;
    }
    if (_id != me.profileId) {
      _id = me.profileId;
      _hitAt = null;
      _lives = _best = me.lives;
      _strikes = me.strikes;
    }
    if (me.lives < _lives || me.strikes > _strikes) _hitAt = now;
    _lives = me.lives;
    _strikes = me.strikes;
    _best = math.max(_best, me.lives);

    final heat = _now(state, me, now);
    if (heat.index >= _heat.index || _heatAt == null) {
      _heatAt = now;
      return _heat = heat;
    }
    // Стихает по ступеньке: враг, мелькнувший за колонной, музыку не дёргает.
    if (now.difference(_heatAt!) < hold) return _heat;
    _heatAt = now;
    return _heat = Heat.values[_heat.index - 1];
  }

  Heat _now(BattleState state, BattleParticipant me, DateTime now) {
    final nearest = _nearing(state, me);
    final hit = _hitAt != null && now.difference(_hitAt!) < hitMemory;
    final fight = hit || nearest < close || _underFire(state, me);
    final dying = _best > 1 && me.lives <= math.max(1, _best * 0.35);
    final ending = state.remainingMs > 0 && state.remainingMs < finale;

    if (fight && (dying || ending)) return Heat.peril;
    if (fight || ending) return Heat.fight;

    return nearest < visible || dying ? Heat.tense : Heat.calm;
  }

  /// Расстояние до ближайшего видимого врага, с поправкой на сближение.
  double _nearing(BattleState state, BattleParticipant me) {
    final sight = state.isMelee ? SightCone.of(state, me, me.position, me.armorAngle, visible, stray: state.strayOf(me)) : null;
    var nearest = double.infinity;
    for (final p in state.participants) {
      if (!p.isActive || state.isDown(p) || me.isFriend(p)) continue;
      final way = p.position - me.position;
      final length = way.length;
      if (length > far) continue;
      final speed = p.velocity - me.velocity;
      final closing = length > 0 ? -(way.x * speed.x + way.y * speed.y) / length : 0.0;
      final distance = length - math.max(0, closing) * ahead;
      final seen = sight == null || BattleState.senses(me, p) || !BattleState.hides(p, me) && sight.touches(p.position, p.radius);
      if (distance < nearest && seen) nearest = distance;
    }
    return nearest;
  }

  bool _underFire(BattleState state, BattleParticipant me) => state.projectiles.any((shell) {
    final way = me.position - shell.position;
    if (way.length > shot || way.x * shell.velocity.x + way.y * shell.velocity.y <= 0) return false;
    final owner = state.participant(shell.ownerId);
    return shell.ownerId != me.profileId && (owner == null || !me.isFriend(owner));
  });
}
