import 'package:front/features/game/domain/battle_state.dart';

/// Лутбоксы, которых на сервере уже нет (TASK-220): игрок на такой наехал, а он не подобран.
/// Настоящий исчезает в том же снимке. Нашёлся — пора просить лутбоксы у сервера.
class GhostPickups {
  /// Столько лутбокс лежит после касания, чтобы считаться призраком.
  static const Duration patience = Duration(seconds: 1);

  /// Обновление не закончилось и за столько — считается потерянным (идёт оно 20 секунд).
  static const Duration limit = Duration(seconds: 40);

  /// Касание — на столько глубже края: координаты с сервера округлены.
  static const double margin = 2;

  final Map<String, (BattlePickup, DateTime)> _touched = {};
  DateTime? _askedAt;

  /// Обновление закончилось: призраков больше нет, следующий — новая просьба.
  void refreshed() {
    _askedAt = null;
    _touched.clear();
  }

  /// Учесть снимок; true — пора просить: среди лутбоксов призрак или часть изменений пропущена
  /// ([missed]). Не чаще раза за обновление.
  bool observe(BattleParticipant? me, List<BattlePickup> pickups, DateTime now, {bool missed = false}) {
    if (missed) {
      _touched.clear();
      _askedAt = now;
      return true;
    }
    if (me == null || !me.isActive) {
      _touched.clear();
      return false;
    }

    final asked = _askedAt;
    if (asked != null && now.difference(asked) < limit) return false;

    final before = Map.of(_touched);
    _touched.clear();

    for (final pickup in pickups) {
      final seen = before[pickup.id];
      // Тот же объект — сервер о нём с тех пор не говорил.
      if (seen != null && identical(seen.$1, pickup)) {
        if (now.difference(seen.$2) >= patience) {
          _touched.clear();
          _askedAt = now;
          return true;
        }
        _touched[pickup.id] = seen;
      } else if (_touches(me, pickup)) {
        _touched[pickup.id] = (pickup, now);
      }
    }
    return false;
  }

  /// Летящий и чужой («только для рук») не подбираются и на сервере.
  static bool _touches(BattleParticipant me, BattlePickup pickup) {
    if (pickup.velocity.x != 0 || pickup.velocity.y != 0 || !pickup.isFor(me)) return false;

    final reach = me.radius + pickup.radius - margin;
    final (dx, dy) = (me.position.x - pickup.position.x, me.position.y - pickup.position.y);

    return dx * dx + dy * dy <= reach * reach;
  }
}
