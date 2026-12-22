import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/infrastructure/zlib/inflate_stub.dart'
    if (dart.library.io) 'package:front/features/game/infrastructure/zlib/inflate_io.dart';

/// Лутбоксы снимка (TASK-171): engine сжимает их, когда их много (pickups_compressed,
/// BattlePickupList в zlib). Распаковать не вышло (браузер, TASK-172) — лутбоксов нет.
List<battle_proto.BattlePickup> pickupsOf(battle_proto.BattleObject battle) {
  if (battle.pickupsCompressed.isEmpty) return battle.pickups;
  final raw = inflate(battle.pickupsCompressed);
  if (raw == null) return const [];
  return battle_proto.BattlePickupList.fromBuffer(raw).pickups;
}
