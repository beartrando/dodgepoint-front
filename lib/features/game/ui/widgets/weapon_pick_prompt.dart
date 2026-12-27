import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Подсказка над правым джойстиком — только в тренировке (TASK-55): игрок подошёл
/// к предмету — что это и что даёт. С TASK-79 — любой предмет: оружие и бонусы.
/// Предмет берётся касанием, сразу; в бою подсказки нет.
class WeaponPickPrompt extends StatelessWidget {
  /// Насколько ближе касания (между краями, ед. арены) подсказка уже видна.
  static const double approach = 80;

  final BattlePickup pickup;

  /// Кто подошёл (TASK-170): мечнику зелёный бонус — «+1» его вида мечей; нет — как прежде.
  final BattleParticipant? me;

  /// Бонусы, которые мечнику дают меч (как loot-table engine, TASK-236).
  static const swordBonuses = {BonusKind.sword};

  const WeaponPickPrompt({super.key, required this.pickup, this.me});

  /// Ближайший предмет в пределах [approach] от края [me]; null — такого нет.
  static BattlePickup? nearby(BattleParticipant me, List<BattlePickup> pickups) {
    BattlePickup? nearest;
    var best = double.infinity;
    for (final p in pickups) {
      final d = (p.position - me.position).length;
      if (d <= p.radius + me.radius + approach && d < best) {
        nearest = p;
        best = d;
      }
    }
    return nearest;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final weapon = pickup.isWeapon;
    final mine = me;
    // Мечи — камень, ножницы или бумага (TASK-170); зелёный бонус мечнику — «+1» его вида.
    final skin = pickup.isSwords
        ? pickup.swordSkin
        : (mine != null && mine.isSwordsman && swordBonuses.contains(pickup.bonus) ? mine.skin : null);
    // «Взрыв» мечнику — временные «мечи» (TASK-178).
    final blades = mine != null && mine.isSwordsman && pickup.bonus == BonusKind.blast;
    final title = blades
        ? WeaponVisuals.skinName(s, SwordSkin.blade)
        : pickup.isSwords
        ? WeaponVisuals.skinName(s, pickup.swordSkin)
        : skin != null
            ? WeaponVisuals.plusOne(s, skin)
            : weapon
                ? WeaponVisuals.weaponName(s, pattern: pickup.weapon, swords: false)
                : mine != null && mine.isSwordsman
                    ? BonusVisuals.swordName(s, pickup.bonus)
                    : BonusVisuals.name(s, pickup.bonus);
    final info = blades
        ? WeaponVisuals.skinInfo(s, SwordSkin.blade)
        : skin != null
        ? WeaponVisuals.skinInfo(s, skin)
        : weapon
            ? WeaponVisuals.weaponInfo(s, pattern: pickup.weapon, swords: false)
            : mine != null && mine.isSwordsman
                ? BonusVisuals.swordInfo(s, pickup.bonus)
                : BonusVisuals.info(s, pickup.bonus);
    final color = weapon ? WeaponVisuals.role(pickup.role) : BonusVisuals.bonus(pickup.bonus);

    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xCC10161F),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BonusVisuals.rarity(pickup.rarity), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (weapon || blades)
              WeaponGlyph(pickup.weapon, color: color, size: 26, swords: pickup.isSwords || blades)
            else
              BonusIcon(pickup.bonus, size: 26, swordsman: mine != null && mine.isSwordsman),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(
                  info,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                Text(
                  weapon ? s.gameWeaponStepOn : s.gameBonusStepOn,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
