import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/ui/widgets/charge_gauges.dart';
import 'package:front/features/game/ui/widgets/effects_bar.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Шкалы заряда и панель действующих бонусов (DODGEPOINT-37).
void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: SizedBox(height: 300, child: child)));

  testWidgets('шкалы: по одной на слот, у каждой — оружие слота, между ними — основное (DODGEPOINT-38)', (tester) async {
    await tester.pumpWidget(host(const ChargeGauges(
      primary: BattleWeapon(WeaponPattern.ring),
      abilities: [
        BattleAbility(slot: AbilitySlot.up, kind: AbilityKind.weapon, charge: 0.5, weapon: BattleWeapon(WeaponPattern.laser, Rarity.epic)),
        BattleAbility(slot: AbilitySlot.down, kind: AbilityKind.weapon, charge: 1, weapon: BattleWeapon(WeaponPattern.spread)),
      ],
    )));

    expect(find.byKey(const ValueKey('gaugeUp')), findsOneWidget);
    expect(find.byKey(const ValueKey('gaugeDown')), findsOneWidget);
    WeaponPattern glyph(String key) => tester.widget<WeaponGlyph>(find.byKey(ValueKey(key))).pattern;
    expect(glyph('weaponUp'), WeaponPattern.laser);
    expect(glyph('weaponDown'), WeaponPattern.spread);
    expect(glyph('weaponPrimary'), WeaponPattern.ring);
  });

  testWidgets('бонусы: оставшиеся секунды, у щита — заряды; закончившиеся не показываются', (tester) async {
    final now = DateTime.utc(2026, 1, 1);
    await tester.pumpWidget(host(EffectsBar(now: now, effects: [
      BattleEffect(kind: BonusKind.speed, rarity: Rarity.rare, until: now.add(const Duration(milliseconds: 4200))),
      BattleEffect(kind: BonusKind.shield, rarity: Rarity.epic, until: now.add(const Duration(seconds: 9)), charges: 2),
      BattleEffect(kind: BonusKind.magnet, rarity: Rarity.common, until: now.subtract(const Duration(seconds: 1))),
    ])));

    expect(find.text('5'), findsOneWidget);
    expect(find.text('×2 9'), findsOneWidget);
    expect(find.byKey(const ValueKey('effect-magnet')), findsNothing);
  });
}
