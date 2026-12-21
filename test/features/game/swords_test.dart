import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';

/// Вращающиеся мечи и сила оружия (TASK-56).
void main() {
  group('мечи нарисованы там, где бьют (TASK-106)', () {
    const orbit = 45.0;
    const radius = 18.0;

    List<List<double>> blades(List<double> angles, List<int> counts) => EntitiesComponent.bladeAngles(
      [for (var i = 0; i < angles.length; i++) BattleSwordSection(angle: angles[i], count: counts[i])],
      angles,
      orbit: orbit,
      radius: radius,
    );

    double apart(double a, double b) => math.atan2(math.sin(a - b), math.cos(a - b)).abs();

    // Стик выжат вправо: углы секций и хитбоксы посчитаны сервером (SwordArena.hitboxes).
    const pressed = [
      5.9190, 0.1441, 0.4842, 0.7502, 0.9826, 1.2051, 1.4375, 1.7054, 2.0554, 2.5966, 3.5811, 4.9947, //
    ];
    const single = [-0.364, 0.144, 0.484, 0.750, 0.983, 1.205, 1.438, 1.705, 2.055, 2.597, -2.702, -1.289];
    const pairs = [
      -0.647, -0.289, -0.004, 0.208, 0.390, 0.541, 0.679, 0.804, 0.923, 1.037, 1.151, 1.264, //
      1.384, 1.509, 1.649, 1.803, 1.992, 2.215, 2.517, 2.898, -2.895, -2.295, -1.703, -1.119,
    ];
    const stacks = [
      -0.468, 0.102, 0.466, 0.742, 0.980, 1.208, 1.446, 1.726, 2.103, 2.707, -2.794, -2.395, -1.595, -1.226, //
    ];

    test('по одному и по два меча в секторе — каждый клинок ровно на своём хитбоксе', () {
      for (final (count, server) in [(1, single), (2, pairs)]) {
        final drawn = blades(pressed, List.filled(12, count)).expand((b) => b).toList();

        expect(drawn, hasLength(server.length));
        for (var i = 0; i < server.length; i++) {
          expect(apart(drawn[i], server[i]), lessThan(0.002), reason: '$count в секторе, меч $i');
        }
      }
    });

    test('стопки: у каждого хитбокса есть клинок, и ни один клинок не вне хитбоксов', () {
      for (final count in [3, 5]) {
        final drawn = blades(pressed, List.filled(12, count)).expand((b) => b).toList();

        for (final hit in stacks) {
          expect(drawn.any((b) => apart(b, hit) < 0.21), isTrue, reason: 'хитбокс $hit, по $count');
        }
        for (final blade in drawn) {
          expect(stacks.any((hit) => apart(blade, hit) <= radius / orbit), isTrue, reason: 'клинок $blade, по $count');
        }
      }
    });

    test('в растянутом секторе мечи по всей ширине, а не кучкой', () {
      final wide = blades(pressed, List.filled(12, 4))[10];

      expect(wide, hasLength(4));
      expect(wide.last - wide.first, greaterThan(0.8));
    });

    test('единственный сектор: стопка вокруг своего угла, клинков по числу хитбоксов', () {
      expect(blades([1], [1]).single, [1]);
      expect(blades([1], [30]).single, hasLength(8));
      expect(blades([], []), isEmpty);
    });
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
              ..swordSections.addAll([
                battle_proto.BattleSwordSection()
                  ..angle = 0.5
                  ..count = 3
                  ..wounded = 1,
                battle_proto.BattleSwordSection()
                  ..angle = 1
                  ..count = 1,
              ])
              ..swordOrbit = 45
              ..swordRadius = 18
              ..skin = battle_proto.SwordSkin.SWORD_SKIN_CAT,
            battle_proto.BattleParticipant()..profileId = 'old',
          ])
          ..swordLength = 100
          ..swordSpin = 1.5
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
      // TASK-89: секции мечей — угол, число мечей и раненых; орбита и радиус.
      expect(me.swords.map((s) => [s.angle, s.count, s.wounded]), [
        [0.5, 3, 1],
        [1.0, 1, 0],
      ]);
      expect(me.swordOrbit, 45);
      expect(me.swordRadius, 18);
      // TASK-124: длина и скорость вращения — с сервера; старый сервер их не шлёт — прежние.
      expect([state.swordLength, state.swordSpin], [100, 1.5]);
      final before = BattleConverter.fromProto(battle_proto.BattleObject()..id = 'b');
      expect([before.swordLength, before.swordSpin], [0, 2 * math.pi]);

      expect(me.skin, SwordSkin.cat);

      final old = state.participant('old')!;
      expect(old.skin, SwordSkin.sword);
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

      await tester.pumpWidget(host(const PrimaryWeaponBadge(weapon: BattleWeapon(WeaponPattern.spread))));

      expect(tester.widget<WeaponGlyph>(find.byKey(const ValueKey('weaponPrimary'))).swords, isFalse);
      expect(find.text('1'), findsOneWidget);
    });

    test('число мечей на значке — по мечам на орбите, а не по силе (TASK-131)', () {
      BattleParticipant swordsman(int power, List<int> sections) => BattleParticipant(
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
        swords: [for (final count in sections) BattleSwordSection(angle: 0, count: count)],
      );

      expect(1 + swordsman(0, []).badgePower, 0);
      expect(1 + swordsman(1, [1]).badgePower, 1);
      expect(1 + swordsman(2, [1, 2]).badgePower, 3);
    });

    test('у стены клинки стоят на дуге от сервера, серединой в угле секции (TASK-131)', () {
      final blades = EntitiesComponent.bladeAngles(
        const [BattleSwordSection(angle: 3, count: 2, reversed: true, arc: 0.8), BattleSwordSection(angle: 4, count: 1)],
        [3, 4],
        orbit: 45,
        radius: 18,
      );

      expect(blades[0].first, closeTo(2.8, 1e-9));
      expect(blades[0].last, closeTo(3.2, 1e-9));
      expect(blades[1], [4]);
    });

    test('бонус «усиление»: свой цвет и значок', () {
      expect(BonusVisuals.icon(BonusKind.weaponBoost), Icons.upgrade);
      expect(BonusVisuals.bonus(BonusKind.weaponBoost), isNot(Colors.white));
    });
  });
}
