import 'dart:math' as math;

import 'package:front/features/game/domain/battle_state.dart';

/// Выбывание участника (TASK-99): каким он был на последнем снимке и когда выбыл.
class EliminationMark {
  final BattleParticipant participant;
  final DateTime at;

  /// Угол разреза, радианы.
  final double cut;

  const EliminationMark(this.participant, this.at, this.cut);

  /// Доля прожитого времени, 0..1.
  double progress(DateTime now) =>
      (now.difference(at).inMicroseconds / EliminationMarks.lifetime.inMicroseconds).clamp(0.0, 1.0);
}

/// Кто только что выбыл: на его месте разрезанный кружок разваливается на половины.
/// Вышедший сам (не выбитый) меток не даёт.
class EliminationMarks {
  static const Duration lifetime = Duration(milliseconds: 1600);

  final math.Random _random;
  final Map<String, BattleParticipant> _active = {};
  final List<EliminationMark> _marks = [];
  BattleState? _seen;

  EliminationMarks([math.Random? random]) : _random = random ?? math.Random();

  void observe(BattleState state, DateTime now) {
    if (identical(state, _seen)) return;
    if (_seen?.id != state.id) {
      _active.clear();
      _marks.clear();
    }
    _seen = state;

    for (final p in state.participants) {
      final before = _active.remove(p.profileId);
      if (p.isActive) {
        _active[p.profileId] = p;
      } else if (before != null && p.state == ParticipantState.eliminated) {
        _marks.add(EliminationMark(before, now, _random.nextDouble() * math.pi));
      }
    }
  }

  List<EliminationMark> active(DateTime now) {
    _marks.removeWhere((m) => now.difference(m.at) >= lifetime);
    return List.unmodifiable(_marks);
  }
}
