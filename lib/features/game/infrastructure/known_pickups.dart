import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/wire_battle.dart';

/// Бонусы битвы на соединении (TASK-89). Полный их список сервер шлёт один раз после
/// подключения, дальше — только новые, сдвинувшиеся и исчезнувшие; после пропуска — участками (TASK-220).
class KnownPickups {
  String? _battleId;
  final Map<String, BattlePickup> _pickups = {};

  /// Учесть снимок и вернуть все бонусы на его момент. Вызывать для каждого снимка по порядку.
  List<BattlePickup> apply(battle_proto.BattleObject battle) {
    if (!battle.pickupChanges || battle.id != _battleId) _pickups.clear();
    _battleId = battle.id;

    battle.removedPickupIds.forEach(_pickups.remove);
    for (final pickup in battle.pickups) {
      _pickups[pickup.id] = BattleConverter.pickupFromProto(pickup);
    }

    return List.unmodifiable(_pickups.values);
  }

  /// Битва, лутбоксы которой известны; null — ещё ни одной.
  String? get battleId => _battleId;

  /// Участок арены после пропуска (TASK-220): чего в нём нет — того больше нет, недостающее добавляется.
  void section(battle_proto.BattlePickupsSection section) {
    if (section.battleId != _battleId) return;

    _pickups.removeWhere((_, pickup) {
      final at = pickup.position;
      return at.x >= section.left && at.x < section.right && at.y >= section.top && at.y < section.bottom;
    });
    for (final pickup in unwirePickups(section.loot)) {
      _pickups[pickup.id] = BattleConverter.pickupFromProto(pickup);
    }
  }
}
