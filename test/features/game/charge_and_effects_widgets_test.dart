import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';
import 'package:front/features/game/ui/widgets/effects_bar.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Значок основного оружия (TASK-61: шкал заряда нет) и панель действующих бонусов (DODGEPOINT-37).
void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: SizedBox(height: 300, child: child)));

  testWidgets('у стика — только значок основного оружия, шкал заряда нет (TASK-61)', (tester) async {
    await tester.pumpWidget(host(const PrimaryWeaponBadge(weapon: BattleWeapon(WeaponPattern.spiral))));

    expect(tester.widget<WeaponGlyph>(find.byKey(const ValueKey('weaponPrimary'))).pattern, WeaponPattern.spiral);
    expect(find.byKey(const ValueKey('gaugeUp')), findsNothing);
    expect(find.byKey(const ValueKey('gaugeDown')), findsNothing);
  });

  testWidgets('бонусы: оставшиеся секунды, у щита тоже (TASK-258); закончившиеся не показываются', (tester) async {
    final now = DateTime.utc(2026, 1, 1);
    await tester.pumpWidget(host(EffectsBar(now: now, effects: [
      BattleEffect(kind: BonusKind.speed, rarity: Rarity.rare, until: now.add(const Duration(milliseconds: 4200))),
      BattleEffect(kind: BonusKind.shield, rarity: Rarity.epic, until: now.add(const Duration(seconds: 9)), charges: 2),
      BattleEffect(kind: BonusKind.magnet, rarity: Rarity.common, until: now.subtract(const Duration(seconds: 1))),
    ])));

    expect(find.text('5'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.byKey(const ValueKey('effect-magnet')), findsNothing);
  });
}
