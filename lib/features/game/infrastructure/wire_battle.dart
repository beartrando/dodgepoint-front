import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;

/// Лутбоксы и снаряды с провода (TASK-175): группы по типу с номерами в бою — обратно в
/// pickups / projectiles и removed_*_ids. Дальше снимок разбирается как раньше.
/// [ownerOf] — владелец снаряда по номеру (KnownFighters).
void unwireBattle(battle_proto.BattleObject battle, String Function(int number) ownerOf) {
  if (battle.hasLoot()) {
    final loot = battle.loot;
    battle.pickups
      ..clear()
      ..addAll(unwirePickups(loot));
    battle.removedPickupIds
      ..clear()
      ..addAll(loot.removed.map((id) => '$id'));
    battle.clearLoot();
  }

  if (battle.hasShots()) {
    final shots = battle.shots;
    battle.projectiles
      ..clear()
      ..addAll(_projectiles(shots.groups, ownerOf));
    battle.removedProjectileIds
      ..clear()
      ..addAll(shots.removed.map((id) => '$id'));
    battle.clearShots();
  }
}

/// Все лутбоксы списка: лежащие и летящие.
Iterable<battle_proto.BattlePickup> unwirePickups(battle_proto.BattlePickups loot) =>
    _pickups(loot.still, moving: false).followedBy(_pickups(loot.moving, moving: true));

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

Iterable<battle_proto.BattleProjectile> _projectiles(
  List<battle_proto.BattleProjectileGroup> groups,
  String Function(int number) ownerOf,
) sync* {
  for (final g in groups) {
    final ownerId = ownerOf(g.owner);
    for (var i = 0; i < g.ids.length; i++) {
      final p = battle_proto.BattleProjectile()
        ..id = '${g.ids[i]}'
        ..ownerId = ownerId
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
