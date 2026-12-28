import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as proto;
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/known_fighters.dart';

/// Бойцы с провода (TASK-252).
void main() {
  const arena = BattleArena(swordRadius: 5, swordRows: [
    SwordRowShape(capacity: 12, hilt: 30, length: 100, reach: 130, spin: 4),
    SwordRowShape(capacity: 24, hilt: 130, length: 100, reach: 230, spin: -4),
  ]);
  proto.BattleFighterName name(int number, String id) => proto.BattleFighterName()
    ..number = number
    ..profileId = id;
  proto.BattleObject snapshot(List<proto.BattleFighter> list, {List<proto.BattleFighterName> names = const [], String id = 'b'}) =>
      proto.BattleObject()
        ..id = id
        ..fighters = (proto.BattleFighters()
          ..list.addAll(list)
          ..names.addAll(names));

  test('поля бойца и мечи — в прежних единицах; рост и ускорение учтены', () {
    final fighter = proto.BattleFighter()
      ..number = 1
      ..state = proto.ParticipantState.PARTICIPANT_ACTIVE
      ..x = 1003
      ..y = -30
      ..vx = -123
      ..radius = 2450
      ..lives = 110
      ..target = 2
      ..armor = 16384
      ..armorArc = 900
      ..armorRadius = 320
      ..growth = 250
      ..spinRate = 1500
      ..swordRows.addAll([
        proto.BattleFighterRow()..count = 12..phase = 16384,
        proto.BattleFighterRow()
          ..count = 2
          ..wounded = 1
          ..swords = [0x00, 0x80, 127, 0x00, 0xc0, 256 - 127],
      ]);
    final battle = snapshot([fighter, proto.BattleFighter()..number = 2], names: [name(1, 'A'), name(2, 'B')]);
    KnownFighters().apply(battle, arena);
    final a = BattleConverter.fromProto(battle).participant('A')!;

    expect((a.position, a.velocity, a.radius, a.lives, a.targetId, a.armorRadius), (const Vec2(100.3, -3), const Vec2(-12.3, 0), 24.5, 1.1, 'B', 32.0));
    expect([a.armorAngle, a.armorArc], everyElement(closeTo(math.pi / 2, 1e-9)));
    expect((a.connected, a.state, a.swordRadius, a.swordReach), (true, ParticipantState.active, 5.0, 232.5));
    final [even, exact] = a.swords;
    expect((even.count, even.capacity, even.hilt, even.length, even.spin, even.angles.length), (12, 12, 32.5, 100.0, 6.0, 0));
    expect(even.phase, closeTo(math.pi / 2, 1e-9));
    expect(exact.angles, [closeTo(math.pi, 1e-6), closeTo(math.pi * 1.5, 1e-6)]);
    expect(exact.velocities, [closeTo(-6, 1e-6), closeTo(6, 1e-6)]);
    expect(exact.wounded, 1);
  });

  test('номера помнятся; неизвестный пропускается, пока не придёт имя; новая битва — номера новые', () {
    final known = KnownFighters();
    final list = [proto.BattleFighter()..number = 1, proto.BattleFighter()..number = 2];
    List<String> ids(proto.BattleObject battle) {
      known.apply(battle, arena);
      return [for (final p in battle.participants) p.profileId];
    }

    expect(ids(snapshot(list, names: [name(1, 'A')])), ['A']);
    expect(ids(snapshot(list)), ['A']);
    expect(ids(snapshot(list, names: [name(2, 'B')])), ['A', 'B']);
    expect(known.nameOf(2), 'B');
    expect(ids(snapshot(list, id: 'next')), isEmpty);
  });

  test('ряд дальше таблицы описывает себя сам; владелец луча — по номеру', () {
    final battle = snapshot([
      proto.BattleFighter()
        ..number = 1
        ..swordRows.addAll([
          proto.BattleFighterRow()..count = 1,
          proto.BattleFighterRow()..count = 1,
          proto.BattleFighterRow()
            ..count = 1
            ..shape = (proto.BattleSwordRowShape()..capacity = 48..reach = 300),
        ]),
    ], names: [name(1, 'A')])
      ..beams.add(proto.BattleBeam()..owner = 1);
    KnownFighters().apply(battle, arena);

    expect((battle.participants.single.swordReach, battle.participants.single.swordRows.last.capacity), (300.0, 48));
    expect(battle.beams.single.ownerId, 'A');
  });
}
