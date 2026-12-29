import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Категории лутбоксов по цвету (TASK-16).
void main() {
  test('каждому бонусу назначена категория', () {
    expect({for (final k in BonusKind.values) if (k != BonusKind.reveal) k: BonusVisuals.category(k)}, {
      BonusKind.unknown: LootCategory.characterModifier,
      BonusKind.heart: LootCategory.characterModifier,
      BonusKind.speed: LootCategory.characterModifier,
      BonusKind.shield: LootCategory.characterModifier,
      BonusKind.magnet: LootCategory.characterModifier,
      BonusKind.fireRate: LootCategory.weaponModifier,
      BonusKind.multishot: LootCategory.weaponModifier,
      BonusKind.blast: LootCategory.weaponModifier,
      BonusKind.weaponBoost: LootCategory.weaponModifier,
      BonusKind.sword: LootCategory.weaponModifier,
      BonusKind.haste: LootCategory.weaponModifier,
      for (final gear in [BonusKind.view, BonusKind.invisibility, BonusKind.dash, BonusKind.sense, BonusKind.trap]) gear: LootCategory.gear,
    });
  });

  test('цвета категорий различны и не совпадают с цветами редкости; оружие — цвет печати', () {
    final categories = LootCategory.values.map(BonusVisuals.categoryColor).toSet();
    final rarities = Rarity.values.map(BonusVisuals.rarity).toSet();

    expect(categories, hasLength(LootCategory.values.length));
    expect(categories.intersection(rarities), isEmpty);
    expect(BonusVisuals.categoryColor(LootCategory.weapon), WeaponVisuals.role(WeaponRole.primary));
  });

  test('жизнь — красная, усиления оружия — зелёные (TASK-118)', () {
    Color of(BonusKind kind) => BonusVisuals.categoryColor(BonusVisuals.category(kind));

    expect(of(BonusKind.heart).r, greaterThan(of(BonusKind.heart).g * 2));
    expect(of(BonusKind.weaponBoost).g, greaterThan(of(BonusKind.weaponBoost).r));
  });
}
