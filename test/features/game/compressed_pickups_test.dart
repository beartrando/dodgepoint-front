import 'dart:io' show ZLibEncoder;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/infrastructure/known_pickups.dart';

void main() {
  test('TASK-171: сжатые engine лутбоксы распаковываются; без сжатия — как прежде', () {
    final list = battle_proto.BattlePickupList()
      ..pickups.addAll([battle_proto.BattlePickup()..id = 'a', battle_proto.BattlePickup()..id = 'b']);
    final packed = battle_proto.BattleObject()
      ..id = 'b1'
      ..pickupsCompressed = ZLibEncoder().convert(list.writeToBuffer());

    expect(KnownPickups().apply(packed).map((p) => p.id), ['a', 'b']);

    final plain = battle_proto.BattleObject()
      ..id = 'b1'
      ..pickups.add(battle_proto.BattlePickup()..id = 'c');
    expect(KnownPickups().apply(plain).map((p) => p.id), ['c']);
  });
}
