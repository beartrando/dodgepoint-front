import 'package:front/features/game/domain/battle_state.dart';

/// За кем наблюдает зритель (TASK-99). Порядок — как участники идут в снимке.
/// Выбыл — [hold] держимся на месте выбывания, затем следующий по списку.
class WatchedPlayer {
  static const Duration hold = Duration(seconds: 2);

  String? _id;
  DateTime? _lostAt;

  /// Участники последнего снимка и место наблюдаемого в нём — если его там уже нет.
  List<BattleParticipant> _participants = const [];
  int _index = -1;

  String? get id => _id;

  /// Новый снимок. Возвращает, за кем смотреть; null — смотреть не за кем.
  String? update(List<BattleParticipant> participants, DateTime now) {
    _participants = participants;
    final index = participants.indexWhere((p) => p.profileId == _id);
    if (index >= 0) _index = index;

    if (index >= 0 && participants[index].isActive) {
      _lostAt = null;
      return _id;
    }

    if (_id != null) {
      _lostAt ??= now;
      if (now.difference(_lostAt!) < hold) return _id;
    }

    // Смотреть больше не за кем — остаёмся на месте, пока кто-нибудь не появится.
    return _step(1) ?? _id;
  }

  /// Кнопка «следующий»: сразу, без паузы.
  String? next() => _step(1) ?? _id;

  /// Кнопка «предыдущий».
  String? previous() => _step(-1) ?? _id;

  /// Ближайший активный в сторону [direction] по кругу; null — других активных нет.
  String? _step(int direction) {
    final count = _participants.length;
    if (count == 0) return null;

    // Наблюдаемый пропал из снимка: на его месте стоит уже следующий.
    final present = _index >= 0 && _index < count && _participants[_index].profileId == _id;
    final from = _index < 0 ? (direction > 0 ? -1 : 0) : (present || direction < 0 ? _index : _index - 1);

    for (var i = 1; i <= count; i++) {
      final index = (from + direction * i) % count;
      final p = _participants[index];
      if (!p.isActive || p.profileId == _id) continue;

      _id = p.profileId;
      _index = index;
      _lostAt = null;
      return _id;
    }
    return null;
  }
}
