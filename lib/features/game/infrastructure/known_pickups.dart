import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/compressed_pickups.dart';

/// Бонусы битвы на соединении (TASK-89). Полный их список сервер шлёт один раз после
/// подключения, дальше — только новые, сдвинувшиеся и исчезнувшие.
class KnownPickups {
  String? _battleId;
  final Map<String, BattlePickup> _pickups = {};

  /// Учесть снимок и вернуть все бонусы на его момент. Вызывать для каждого снимка по порядку.
  List<BattlePickup> apply(battle_proto.BattleObject battle) {
    if (!battle.pickupChanges || battle.id != _battleId) _pickups.clear();
    _battleId = battle.id;

    battle.removedPickupIds.forEach(_pickups.remove);
    for (final pickup in pickupsOf(battle)) {
      _pickups[pickup.id] = BattleConverter.pickupFromProto(pickup);
    }

    return List.unmodifiable(_pickups.values);
  }
}
