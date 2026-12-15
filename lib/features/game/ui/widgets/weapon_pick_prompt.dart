import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Подсказка над правым джойстиком — только в тренировке (TASK-55): игрок подошёл
/// к лутбоксу с оружием — что это за оружие. Оружие берётся касанием, сразу; в бою
/// подсказки нет.
class WeaponPickPrompt extends StatelessWidget {
  /// Насколько ближе касания (между краями, ед. арены) подсказка уже видна.
  static const double approach = 80;

  final BattlePickup pickup;

  const WeaponPickPrompt({super.key, required this.pickup});

  /// Ближайший лутбокс с оружием в пределах [approach] от края [me]; null — такого нет.
  static BattlePickup? nearby(BattleParticipant me, List<BattlePickup> pickups) {
    BattlePickup? nearest;
    var best = double.infinity;
    for (final p in pickups) {
      if (!p.isWeapon) continue;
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
    final color = WeaponVisuals.role(pickup.role);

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
            WeaponGlyph(pickup.weapon, color: color, size: 26, swords: pickup.isSwords),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  WeaponVisuals.weaponName(s, pattern: pickup.weapon, swords: pickup.isSwords),
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(WeaponVisuals.weaponInfo(s, pattern: pickup.weapon, swords: pickup.isSwords), style: const TextStyle(color: Colors.white, fontSize: 12)),
                Text(s.gameWeaponStepOn, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
