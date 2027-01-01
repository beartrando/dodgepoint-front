import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// За кем наблюдает зритель (TASK-99). Пока боец жив, камера на нём (TASK-298, TASK-301). Погиб — [hold] держимся
/// на месте гибели, затем ближайший к нему живой. Порядок для стрелок — как участники идут в снимке.
class WatchedPlayer {
  static const Duration hold = Duration(seconds: 2);

  String? _id;
  DateTime? _lostAt;

  /// Где наблюдаемого последний раз видели живым.
  Vec2? _place;

  /// Последний снимок и место наблюдаемого в нём — если его там уже нет.
  BattleState? _state;
  int _index = -1;

  String? get id => _id;

  /// Новый снимок. Возвращает, за кем смотреть; null — смотреть не за кем.
  String? update(BattleState state, DateTime now) {
    _state = state;
    final index = state.participants.indexWhere((p) => p.profileId == _id);
    if (index >= 0) _index = index;

    if (index >= 0 && _alive(state.participants[index])) {
      _lostAt = null;
      _place = state.participants[index].position;
      return _id;
    }

    if (_id != null) {
      _lostAt ??= now;
      if (now.difference(_lostAt!) < hold) return _id;
    }

    // Смотреть больше не за кем — остаёмся на месте, пока кто-нибудь не появится.
    return _nearest() ?? _id;
  }

  /// Кнопка «следующий»: сразу, без паузы.
  String? next() => _step(1) ?? _id;

  /// Кнопка «предыдущий».
  String? previous() => _step(-1) ?? _id;

  /// В ближнем бою погибший лежит и ждёт возвращения.
  bool _alive(BattleParticipant p) => p.isActive && !_state!.isDown(p);

  /// Ближайший к месту гибели; место неизвестно — первый по списку.
  String? _nearest() {
    final place = _place;
    final participants = _state?.participants ?? const <BattleParticipant>[];
    int? best;
    for (var i = 0; i < participants.length; i++) {
      if (!_alive(participants[i]) || participants[i].profileId == _id) continue;
      if (best == null || place != null && (participants[i].position - place).length < (participants[best].position - place).length) best = i;
    }
    return best == null ? null : _take(best);
  }

  /// Ближайший живой в сторону [direction] по кругу; null — других живых нет.
  String? _step(int direction) {
    final participants = _state?.participants ?? const <BattleParticipant>[];
    final count = participants.length;
    if (count == 0) return null;

    // Наблюдаемый пропал из снимка: на его месте стоит уже следующий.
    final present = _index >= 0 && _index < count && participants[_index].profileId == _id;
    final from = _index < 0 ? (direction > 0 ? -1 : 0) : (present || direction < 0 ? _index : _index - 1);

    for (var i = 1; i <= count; i++) {
      final index = (from + direction * i) % count;
      if (_alive(participants[index]) && participants[index].profileId != _id) return _take(index);
    }
    return null;
  }

  String _take(int index) {
    final p = _state!.participants[index];
    _index = index;
    _lostAt = null;
    _place = p.position;
    return _id = p.profileId;
  }
}
