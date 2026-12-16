import 'package:front/features/game/domain/battle_state.dart';

/// Попадание по участнику (TASK-66): сколько жизней снято и когда это увидели.
class DamageMark {
  final String profileId;
  final int amount;
  final DateTime at;

  const DamageMark(this.profileId, this.amount, this.at);

  /// Доля прожитого времени метки, 0..1.
  double progress(DateTime now) =>
      (now.difference(at).inMicroseconds / DamageMarks.lifetime.inMicroseconds).clamp(0.0, 1.0);
}

/// Метки урона (TASK-66): по снимкам видно, у кого убыли жизни, — на месте
/// участника вспышка и всплывающее «−N». Новый снимок сравнивается с прошлым;
/// рост жизней (сердце, возвращение в бой) меток не даёт.
class DamageMarks {
  static const Duration lifetime = Duration(milliseconds: 700);

  final Map<String, int> _lives = {};
  final List<DamageMark> _marks = [];
  BattleState? _seen;

  /// Учесть снимок [state] (тот же снимок повторно не учитывается).
  void observe(BattleState state, DateTime now) {
    if (identical(state, _seen)) return;
    _seen = state;

    final lives = <String, int>{};
    for (final p in state.participants) {
      final before = _lives[p.profileId];
      if (before != null && p.lives < before) {
        _marks.add(DamageMark(p.profileId, before - p.lives, now));
      }
      lives[p.profileId] = p.lives;
    }
    _lives
      ..clear()
      ..addAll(lives);
  }

  /// Живые метки на момент [now]; устаревшие убираются.
  List<DamageMark> active(DateTime now) {
    _marks.removeWhere((m) => now.difference(m.at) >= lifetime);
    return List.unmodifiable(_marks);
  }
}
