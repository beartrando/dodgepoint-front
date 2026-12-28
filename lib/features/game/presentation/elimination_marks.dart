import 'dart:math' as math;

import 'package:front/features/game/domain/battle_state.dart';

/// Выбывание участника (TASK-99) или выход из боя (TASK-160): каким он был на последнем снимке и когда.
class EliminationMark {
  final BattleParticipant participant;
  final DateTime at;

  /// Угол разреза, радианы.
  final double cut;

  /// Вышел сам (TASK-160): кружок сжимается и гаснет, а не разваливается.
  final bool left;

  const EliminationMark(this.participant, this.at, this.cut, {this.left = false});

  Duration get lifetime => left ? EliminationMarks.leaveLifetime : EliminationMarks.lifetime;

  /// Доля прожитого времени, 0..1.
  double progress(DateTime now) => (now.difference(at).inMicroseconds / lifetime.inMicroseconds).clamp(0.0, 1.0);
}

/// Кто только что выбыл: на его месте разрезанный кружок разваливается на половины.
/// Кто вышел сам или пропал из снимка (TASK-160) — метка выхода: кружок сжимается и гаснет.
class EliminationMarks {
  static const Duration lifetime = Duration(milliseconds: 1600);
  static const Duration leaveLifetime = Duration(milliseconds: 700);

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

    final previous = Map.of(_active);
    _active.clear();
    for (final p in state.participants) {
      final before = previous.remove(p.profileId);
      if (state.isDown(p)) {
        // Ближний бой (TASK-262): разваливается сразу, вернётся через несколько секунд.
        if (before != null) _marks.add(EliminationMark(before, now, _random.nextDouble() * math.pi));
      } else if (p.isActive) {
        // Погиб и тут же появился у своей базы (TASK-209): разваливается там, где стоял.
        if (before != null && before.respawns != p.respawns) {
          _marks.add(EliminationMark(before, now, _random.nextDouble() * math.pi));
        }
        _active[p.profileId] = p;
      } else if (before != null && p.state == ParticipantState.eliminated) {
        _marks.add(EliminationMark(before, now, _random.nextDouble() * math.pi));
      } else if (before != null) {
        _marks.add(EliminationMark(before, now, 0, left: true));
      }
    }
    // Был активен и пропал из снимка — тоже ушёл.
    for (final before in previous.values) {
      _marks.add(EliminationMark(before, now, 0, left: true));
    }
  }

  List<EliminationMark> active(DateTime now) {
    _marks.removeWhere((m) => now.difference(m.at) >= m.lifetime);
    return List.unmodifiable(_marks);
  }
}
