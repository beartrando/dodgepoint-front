import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Подсказка над правым джойстиком (DODGEPOINT-38): игрок касается лутбокса с
/// оружием — что это за оружие и как его взять.
class WeaponPickPrompt extends StatelessWidget {
  final BattlePickup pickup;

  const WeaponPickPrompt({super.key, required this.pickup});

  /// Ближайший лутбокс с оружием, которого касается [me]; null — такого нет.
  static BattlePickup? touched(BattleParticipant me, List<BattlePickup> pickups) {
    BattlePickup? nearest;
    var best = double.infinity;
    for (final p in pickups) {
      if (!p.isWeapon) continue;
      final d = (p.position - me.position).length;
      if (d <= p.radius + me.radius && d < best) {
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
    final role = pickup.role == WeaponRole.primary ? s.gameWeaponPrimary : s.gameWeaponSecondary;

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
            WeaponGlyph(pickup.weapon, color: color, size: 26),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${WeaponVisuals.name(s, pickup.weapon)} · $role',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(s.gamePickWeapon, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
