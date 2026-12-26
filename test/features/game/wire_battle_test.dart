import 'dart:io' show ZLibEncoder;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/known_pickups.dart';
import 'package:front/features/game/infrastructure/wire_battle.dart';

void main() {
  battle_proto.BattlePickups loot() => battle_proto.BattlePickups()
    ..still.add(battle_proto.BattlePickupGroup()
      ..swordSkin = battle_proto.SwordSkin.SWORD_SKIN_ROCK
      ..ids.addAll([1, 2])
      ..positions.addAll([10, 20, 30, 40]))
    ..moving.add(battle_proto.BattlePickupGroup()
      ..ids.add(3)
      ..positions.addAll([5, 6])
      ..velocities.addAll([7, -8]))
    ..removed.add(9);

  test('TASK-175: группы лутбоксов — обратно в список с номерами; летящие со скоростью', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..loot = loot();
    unwireBattle(battle);

    expect(battle.pickups.map((p) => [p.id, p.position.x, p.position.y, p.velocity.x, p.velocity.y]), [
      ['1', 10.0, 20.0, 0.0, 0.0],
      ['2', 30.0, 40.0, 0.0, 0.0],
      ['3', 5.0, 6.0, 7.0, -8.0],
    ]);
    expect(battle.pickups.first.swordSkin, battle_proto.SwordSkin.SWORD_SKIN_ROCK);
    expect(battle.removedPickupIds, ['9']);
    expect(battle.hasLoot(), isFalse);
  });

  test('TASK-191: сгруппированный лутбокс — число доходит до KnownPickups; 0 — один', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..loot = (battle_proto.BattlePickups()
        ..still.add(battle_proto.BattlePickupGroup()
          ..ids.add(1)
          ..positions.addAll([10, 20])
          ..count = 5)
        ..still.add(battle_proto.BattlePickupGroup()
          ..ids.add(2)
          ..positions.addAll([30, 40])));
    unwireBattle(battle);

    expect(KnownPickups().apply(battle).map((p) => p.count), [5, 1]);
  });

  test('TASK-229: лутбокс только для рук виден с руками и временными «мечами», с постоянными — нет', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..loot = (battle_proto.BattlePickups()
        ..still.add(battle_proto.BattlePickupGroup()
          ..ids.add(1)
          ..positions.addAll([10, 20])
          ..handsOnly = true)
        ..still.add(battle_proto.BattlePickupGroup()
          ..ids.add(2)
          ..positions.addAll([30, 40])))
      ..participants.addAll([
        // Руки, временные «мечи», постоянные.
        battle_proto.BattleParticipant()..profileId = 'hands',
        battle_proto.BattleParticipant()
          ..profileId = 'blast'
          ..skin = battle_proto.SwordSkin.SWORD_SKIN_BLADE
          ..victoryProgress = 0.3,
        battle_proto.BattleParticipant()
          ..profileId = 'blades'
          ..skin = battle_proto.SwordSkin.SWORD_SKIN_BLADE
          ..victoryProgress = 0.6,
      ]);
    unwireBattle(battle);
    final pickups = KnownPickups().apply(battle);
    final state = BattleConverter.fromProto(battle, pickups: pickups);

    expect([
      for (final id in ['hands', 'blast', 'blades', 'none']) pickups.where((p) => p.isFor(state.participant(id))).length,
    ], [2, 2, 1, 2]);
  });

  test('TASK-175: сжатые лутбоксы распаковываются и доходят до KnownPickups', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..pickupsCompressed = ZLibEncoder().convert(loot().writeToBuffer());
    unwireBattle(battle);

    expect(KnownPickups().apply(battle).map((p) => p.id), ['1', '2', '3']);
  });

  test('TASK-175: снаряды — номера, позиции, скорость, траектории по порядку', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..shots = (battle_proto.BattleProjectiles()
        ..groups.add(battle_proto.BattleProjectileGroup()
          ..ownerId = 'A'
          ..ids.addAll([4, 5])
          ..positions.addAll([1, 2, 3, 4])
          ..velocities.addAll([10, 0, 0, 10])
          ..ages.addAll([0.5, 0.25])
          ..waves.addAll([battle_proto.BattleProjectileWave()..amplitude = 3, battle_proto.BattleProjectileWave()..amplitude = 3]))
        ..removed.add(1));
    unwireBattle(battle);

    expect(battle.projectiles.map((p) => [p.id, p.ownerId, p.position.x, p.velocity.y, p.age]), [
      ['4', 'A', 1.0, 0.0, 0.5],
      ['5', 'A', 3.0, 10.0, 0.25],
    ]);
    expect(battle.projectiles[1].wave.amplitude, 3);
    expect(battle.removedProjectileIds, ['1']);
  });
}
