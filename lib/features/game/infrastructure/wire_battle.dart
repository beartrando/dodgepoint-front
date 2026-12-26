import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/infrastructure/zlib/inflate_stub.dart'
    if (dart.library.io) 'package:front/features/game/infrastructure/zlib/inflate_io.dart';

/// Лутбоксы и снаряды с провода (TASK-175): группы по типу с номерами в бою (лутбоксы от порога —
/// сжатием) — обратно в pickups / projectiles и removed_*_ids. Дальше снимок разбирается как раньше.
/// Распаковать сжатое не вышло (браузер, TASK-172) — лутбоксов в снимке нет.
void unwireBattle(battle_proto.BattleObject battle) {
  battle_proto.BattlePickups? loot;
  if (battle.pickupsCompressed.isNotEmpty) {
    final raw = inflate(battle.pickupsCompressed);
    if (raw != null) loot = battle_proto.BattlePickups.fromBuffer(raw);
    battle.clearPickupsCompressed();
  } else if (battle.hasLoot()) {
    loot = battle.loot;
  }

  if (loot != null) {
    battle.pickups
      ..clear()
      ..addAll(_pickups(loot.still, moving: false))
      ..addAll(_pickups(loot.moving, moving: true));
    battle.removedPickupIds
      ..clear()
      ..addAll(loot.removed.map((id) => '$id'));
    battle.clearLoot();
  }

  if (battle.hasShots()) {
    final shots = battle.shots;
    battle.projectiles
      ..clear()
      ..addAll(_projectiles(shots.groups));
    battle.removedProjectileIds
      ..clear()
      ..addAll(shots.removed.map((id) => '$id'));
    battle.clearShots();
  }
}

battle_proto.Vec2 _vec(List<int> xy, int i) => battle_proto.Vec2()
  ..x = xy[2 * i].toDouble()
  ..y = xy[2 * i + 1].toDouble();

Iterable<battle_proto.BattlePickup> _pickups(List<battle_proto.BattlePickupGroup> groups, {required bool moving}) sync* {
  for (final g in groups) {
    for (var i = 0; i < g.ids.length; i++) {
      yield battle_proto.BattlePickup()
        ..id = '${g.ids[i]}'
        ..kind = g.kind
        ..rarity = g.rarity
        ..bonus = g.bonus
        ..weapon = g.weapon
        ..role = g.role
        ..weaponType = g.weaponType
        ..swordSkin = g.swordSkin
        ..radius = g.radius
        ..count = g.count
        ..handsOnly = g.handsOnly
        ..position = _vec(g.positions, i)
        ..velocity = moving ? _vec(g.velocities, i) : battle_proto.Vec2();
    }
  }
}

Iterable<battle_proto.BattleProjectile> _projectiles(List<battle_proto.BattleProjectileGroup> groups) sync* {
  for (final g in groups) {
    for (var i = 0; i < g.ids.length; i++) {
      final p = battle_proto.BattleProjectile()
        ..id = '${g.ids[i]}'
        ..ownerId = g.ownerId
        ..weapon = g.weapon
        ..pattern = g.pattern
        ..damage = g.damage
        ..radius = g.radius
        ..position = _vec(g.positions, i)
        ..velocity = _vec(g.velocities, i);
      if (i < g.turns.length) p.turn = g.turns[i];
      if (i < g.ages.length) p.age = g.ages[i];
      if (i < g.waves.length) p.wave = g.waves[i];
      if (i < g.spirals.length) p.spiral = g.spirals[i];
      yield p;
    }
  }
}
