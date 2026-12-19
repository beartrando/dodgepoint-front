import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';

/// Вращающиеся мечи и сила оружия (TASK-56).
void main() {
  group('секции мечей (TASK-89)', () {
    test('в секции рисуется не больше 4 клинков; раненых — по счётчику, не больше показанных', () {
      expect(EntitiesComponent.visibleSwords(const BattleSwordSection(angle: 0, count: 2, wounded: 1)), (
        shown: 2,
        hurt: 1,
      ));
      expect(EntitiesComponent.visibleSwords(const BattleSwordSection(angle: 0, count: 30, wounded: 6)), (
        shown: 4,
        hurt: 4,
      ));
      expect(EntitiesComponent.visibleSwords(const BattleSwordSection(angle: 0, count: 3)), (shown: 3, hurt: 0));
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
              ..swordRadius = 18,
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
      // TASK-89: секции мечей — угол, число мечей и раненых; орбита и радиус.
      expect(me.swords.map((s) => [s.angle, s.count, s.wounded]), [
        [0.5, 3, 1],
        [1.0, 1, 0],
      ]);
      expect(me.swordOrbit, 45);
      expect(me.swordRadius, 18);

      final old = state.participant('old')!;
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

    test('бонус «усиление»: свой цвет и значок', () {
      expect(BonusVisuals.icon(BonusKind.weaponBoost), Icons.upgrade);
      expect(BonusVisuals.bonus(BonusKind.weaponBoost), isNot(Colors.white));
    });
  });
}
