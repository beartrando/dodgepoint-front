import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';

battle_proto.Vec2 _v(double x, double y) => battle_proto.Vec2()
  ..x = x
  ..y = y;

/// Вращающиеся мечи и сила оружия (TASK-56).
void main() {
  group('снимок', () {
    test('мечник: тип оружия, сила, мечи; урон снаряда; лутбоксы с мечами и усилением', () {
      final state = BattleConverter.fromProto(battle_proto.BattleObject()
        ..id = 'b1'
        ..participants.addAll([
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..primary = (battle_proto.BattleWeapon()..type = battle_proto.WeaponType.WEAPON_TYPE_SWORDS)
            ..power = 2
            ..swords.add(battle_proto.BattleSword()
              ..position = _v(45, 0)
              ..radius = 9
              ..health = 1
              ..maxHealth = 2
              ..angle = 0.5),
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
        ]));

      final me = state.participant('me')!;
      expect(me.isSwordsman, isTrue);
      expect(me.power, 2);
      expect(me.swords.single.position, const Vec2(45, 0));
      expect(me.swords.single.healthRatio, 0.5);
      expect(me.swords.single.angle, 0.5);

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
    Widget host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

    testWidgets('значок у стика: мечи и число мечей; у стрелка — выстрелов за цикл (TASK-65)', (tester) async {
      await tester.pumpWidget(host(const PrimaryWeaponBadge(
        weapon: BattleWeapon(WeaponPattern.single, Rarity.common, WeaponType.swords),
        power: 3,
      )));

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
