import 'package:front/features/game/domain/battle_state.dart';

/// Попадание по участнику (TASK-66): кого и когда ранили.
class DamageMark {
  final String profileId;
  final DateTime at;

  const DamageMark(this.profileId, this.at);

  /// Доля прожитого времени метки, 0..1.
  double progress(DateTime now) =>
      (now.difference(at).inMicroseconds / DamageMarks.lifetime.inMicroseconds).clamp(0.0, 1.0);
}

/// Метки урона (TASK-66): по снимкам видно, у кого убыли жизни, — на месте
/// участника красная вспышка (TASK-116). Новый снимок сравнивается с прошлым;
/// рост жизней (сердце, возвращение в бой) меток не даёт. Новое попадание начинает вспышку заново.
class DamageMarks {
  static const Duration lifetime = Duration(milliseconds: 400);

  final Map<String, (double, int)> _lives = {};
  final Map<String, DamageMark> _marks = {};
  BattleState? _seen;

  /// Учесть снимок [state] (тот же снимок повторно не учитывается).
  void observe(BattleState state, DateTime now) {
    if (identical(state, _seen)) return;
    _seen = state;

    final lives = <String, (double, int)>{};
    for (final p in state.participants) {
      final before = _lives[p.profileId];
      if (before != null && before.$2 == p.respawns && p.lives < before.$1) {
        _marks[p.profileId] = DamageMark(p.profileId, now);
      }
      lives[p.profileId] = (p.lives, p.respawns);
    }
    _lives
      ..clear()
      ..addAll(lives);
  }

  /// Живые метки на момент [now]; устаревшие убираются.
  List<DamageMark> active(DateTime now) {
    _marks.removeWhere((_, m) => now.difference(m.at) >= lifetime);
    return List.unmodifiable(_marks.values);
  }
}
