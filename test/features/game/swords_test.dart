import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/sword_rows_layout.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';

/// Вращающиеся мечи и сила оружия (TASK-56).
void main() {
  test('TASK-169: углы и скорости мечей внешнего ряда со снимка; несовпадение длин — без углов', () {
    BattleSwordRow row(List<double> angles, List<double> velocities) => BattleConverter.fromProto(
          battle_proto.BattleObject()
            ..id = 'b1'
            ..participants.add(battle_proto.BattleParticipant()
              ..profileId = 'me'
              ..swordRows.add(battle_proto.BattleSwordRow()
                ..count = 2
                ..capacity = 6
                ..angles.addAll(angles)
                ..velocities.addAll(velocities))),
        ).participants.first.swords.first;

    final ok = row([0.5, 2], [1.5, -1.5]);
    expect(ok.angles, [0.5, 2]);
    expect(ok.velocities, [1.5, -1.5]);
    expect(row([0.5, 2], [1.5]).angles, isEmpty);
  });

  group('снимок', () {
    test('мечник: тип оружия, сила, мечи; урон снаряда; лутбоксы с мечами и усилением', () {
      final state = BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..id = 'b1'
          ..participants.addAll([
            battle_proto.BattleParticipant()
              ..profileId = 'me'
              ..primary = (battle_proto.BattleWeapon()..type = battle_proto.WeaponType.WEAPON_TYPE_SWORDS)
              ..power = 2
              ..swordRows.addAll([
                battle_proto.BattleSwordRow()
                  ..count = 12
                  ..capacity = 12
                  ..phase = 0.5
                  ..spin = 1.5
                  ..hilt = 27
                  ..length = 100
                  ..wounded = 1,
                battle_proto.BattleSwordRow()
                  ..count = 3
                  ..capacity = 24
                  ..phase = 1
                  ..spin = -3
                  ..hilt = 127
                  ..length = 60,
              ])
              ..swordOrbit = 45
              ..swordRadius = 18
              ..swordReach = 187
              ..skin = battle_proto.SwordSkin.SWORD_SKIN_PAPER,
            battle_proto.BattleParticipant()..profileId = 'old',
          ])
          ..projectiles.addAll([
            battle_proto.BattleProjectile()
              ..id = 'p1'
              ..damage = 4,
            battle_proto.BattleProjectile()..id = 'p2',
          ])
          ..pickups.addAll([
            battle_proto.BattlePickup()
              ..id = 's'
              ..weapon = battle_proto.WeaponPattern.PATTERN_SINGLE
              ..weaponType = battle_proto.WeaponType.WEAPON_TYPE_SWORDS,
            battle_proto.BattlePickup()
              ..id = 'b'
              ..bonus = battle_proto.BonusKind.BONUS_WEAPON_BOOST,
          ]),
      );

      final me = state.participant('me')!;
      expect(me.isSwordsman, isTrue);
      expect(me.power, 2);
      // TASK-135: ряды мечей — мечи, места, угол, скорость, рукоять, длина, раненые.
      expect(me.swords.map((r) => [r.count, r.capacity, r.phase, r.spin, r.hilt, r.length, r.wounded]), [
        [12, 12, 0.5, 1.5, 27.0, 100.0, 1],
        [3, 24, 1.0, -3.0, 127.0, 60.0, 0],
      ]);
      expect([me.swordRadius, me.swordReach], [18, 187]);
      expect(me.badgePower, 14);
      expect(state.swordLength, 100);
      expect(BattleConverter.fromProto(battle_proto.BattleObject()..id = 'b').swordLength, 100);

      expect(me.skin, SwordSkin.paper);

      final old = state.participant('old')!;
      expect(old.skin, SwordSkin.rock);
      expect(old.isSwordsman, isFalse);
      expect(old.power, 0);
      expect(old.swords, isEmpty);

      expect(state.projectiles.map((p) => p.damage), [4, 1]);
      expect(state.pickups[0].isSwords, isTrue);
      expect(state.pickups[0].isWeapon, isTrue);
      expect(state.pickups[1].bonus, BonusKind.weaponBoost);
      expect(state.pickups[1].isWeapon, isFalse);
    });
  });

  group('вид', () {
    Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('значок у стика: мечи и число мечей; у стрелка — выстрелов за цикл (TASK-65)', (tester) async {
      await tester.pumpWidget(
        host(
          const PrimaryWeaponBadge(
            weapon: BattleWeapon(WeaponPattern.single, Rarity.common, WeaponType.swords),
            power: 3,
          ),
        ),
      );

      expect(tester.widget<WeaponGlyph>(find.byKey(const ValueKey('weaponPrimary'))).swords, isTrue);
      expect(find.text('4'), findsOneWidget);

      await tester.pumpWidget(host(const PrimaryWeaponBadge(weapon: BattleWeapon(WeaponPattern.wave))));

      expect(tester.widget<WeaponGlyph>(find.byKey(const ValueKey('weaponPrimary'))).swords, isFalse);
      expect(find.text('1'), findsOneWidget);
    });

    test('число мечей на значке — по мечам в рядах, а не по силе (TASK-131, TASK-135)', () {
      BattleParticipant swordsman(int power, List<int> rows) => BattleParticipant(
        profileId: 'a',
        state: ParticipantState.active,
        connected: true,
        position: Vec2.zero,
        velocity: Vec2.zero,
        radius: 18,
        lives: 5,
        invulnerableUntil: null,
        targetId: null,
        aim: Vec2.zero,
        primary: const BattleWeapon(WeaponPattern.single, Rarity.common, WeaponType.swords),
        power: power,
        swords: [for (final count in rows) BattleSwordRow(count: count)],
      );

      expect(1 + swordsman(0, []).badgePower, 0);
      expect(1 + swordsman(1, [1]).badgePower, 1);
      expect(1 + swordsman(2, [12, 2]).badgePower, 14);
    });

    test('ряд без стен — мечи поровну по кругу от угла ряда (TASK-135)', () {
      final angles = SwordRowsLayout.angles(4, 0.5, null);

      for (var i = 0; i < 4; i++) {
        expect(angles[i], closeTo(0.5 + i * math.pi / 2, 1e-9));
      }
    });

    test('TASK-271: в стене меч рисуется у её края, а не сквозь неё; лутбокс — тоже', () {
      const arcs = [(from: 1.0, width: 2.0), (from: 4.0, width: 1.0)];
      expect(SwordRowsLayout.outOfWall(7, null), 7);
      expect(SwordRowsLayout.outOfWall(2, arcs), 2);
      expect(SwordRowsLayout.outOfWall(0.8, arcs), 1.0);
      expect(SwordRowsLayout.outOfWall(3.2, arcs), 3.0);
      expect(SwordRowsLayout.outOfWall(3.8, arcs), 4.0);
      expect(SwordRowsLayout.outOfWall(3.8, const []), isNull);

      final state = BattleState(
        id: 'b', status: BattleStatus.started, mapWidth: 2000, mapHeight: 2000, participants: const [], projectiles: const [],
        pickups: const [], receivedAt: DateTime(2026), columns: const [BattleColumn(Vec2(1500, 1000), 100)],
      );
      expect(state.outOfWalls(const Vec2(1420, 1000), 10).x, closeTo(1390, 1e-6));
      expect(state.outOfWalls(const Vec2(1995, 1000), 10).x, closeTo(1990, 1e-6));
      expect(state.outOfWalls(const Vec2(700, 1000), 10), const Vec2(700, 1000));
    });

    test('у стены — мечи только на свободной дуге и в стену не входят (TASK-135)', () {
      const center = Vec2(1000, 1000);
      const owner = Vec2(1000 + 940, 1000);
      final arcs = SwordRowsLayout.freeArcs(owner, 45, 109, 18, center: center, wall: 1000)!;

      expect(arcs, isNotEmpty);
      for (final angle in SwordRowsLayout.angles(12, 0.3, arcs)) {
        final d = Vec2(math.cos(angle), math.sin(angle));
        expect(SwordRowsLayout.touchesWall(center, 1000, 0, owner + d * 45, owner + d * 109, 18 - 1e-3), isFalse);
      }
      expect(SwordRowsLayout.freeArcs(center, 45, 109, 18, center: center, wall: 1000), isNull);
    });

    test('дуги между кадрами (TASK-155): стоит на месте — те же, сдвинулся — заново; дальние колонны не мешают', () {
      const center = Vec2(1000, 1000);
      const near = BattleColumn(Vec2(1400, 1000), 50);
      const far = BattleColumn(Vec2(600, 600), 80);
      final cache = SwordArcsCache();
      List<SwordArc>? arcs(Vec2 owner) =>
          cache.of('p', 0, owner, 45, 109, 18, center: center, wall: 1000, columns: const [near, far]);

      final first = arcs(const Vec2(1300, 1000));
      expect(first, isNotEmpty);
      expect(identical(arcs(const Vec2(1300.5, 1000)), first), isTrue);
      expect(identical(arcs(const Vec2(1310, 1000)), first), isFalse);
      expect(
        SwordRowsLayout.freeArcs(const Vec2(1300, 1000), 45, 109, 18, center: center, wall: 1000, columns: const [near]),
        first,
      );
    });

    test('у колонны вразброс — мечи тоже только на свободной дуге (TASK-150)', () {
      const center = Vec2(1000, 1000);
      const owner = Vec2(1300, 1000);
      const columns = [BattleColumn(Vec2(1400, 1000), 50)];
      final arcs = SwordRowsLayout.freeArcs(owner, 45, 109, 18, center: center, wall: 1000, columns: columns)!;

      expect(arcs, isNotEmpty);
      for (final angle in SwordRowsLayout.angles(12, 0.3, arcs)) {
        final d = Vec2(math.cos(angle), math.sin(angle));
        expect(SwordRowsLayout.touchesWall(center, 1000, 0, owner + d * 45, owner + d * 109, 18 - 1e-3, columns: columns), isFalse);
      }
      expect(SwordRowsLayout.freeArcs(owner, 45, 109, 18, center: center, wall: 1000), isNull);
    });

    test('бонус «усиление»: свой цвет и значок', () {
      expect(BonusVisuals.icon(BonusKind.weaponBoost), Icons.upgrade);
      expect(BonusVisuals.bonus(BonusKind.weaponBoost), isNot(Colors.white));
    });
  });
}
