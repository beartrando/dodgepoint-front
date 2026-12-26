import 'package:front/features/game/domain/battle_state.dart';

/// Сколько своих мечей сломалось между снимками (TASK-181).
class SwordBreaks {
  BattleParticipant? _last;

  /// Новый снимок своего участника; вернёт, сколько мечей он потерял. Апгрейд (мечи обменяны на
  /// один «меч»), выбывание и смена оружия — не слом.
  int observe(BattleParticipant? me) {
    final last = _last;
    _last = me;

    if (me == null || last == null || !me.isActive || !last.isActive) return 0;
    // Появился у базы с начальными мечами (TASK-209).
    if (me.respawns != last.respawns) return 0;
    if (!me.isSwordsman || !last.isSwordsman) return 0;
    if (me.hasPermanentBlades != last.hasPermanentBlades) return 0;

    final lost = last.itemCount - me.itemCount;
    return lost > 0 ? lost : 0;
  }

  void reset() => _last = null;
}
