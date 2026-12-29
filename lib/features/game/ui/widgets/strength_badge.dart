import 'package:flutter/widgets.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/ui/widgets/melee_badge.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';

/// Сила бойца рядом с его жизнями (TASK-276): в ближнем бою — урон удара, иначе — оружие и его сила.
class StrengthBadge extends StatelessWidget {
  final BattleState battle;
  final BattleParticipant? fighter;

  const StrengthBadge({super.key, required this.battle, required this.fighter});

  @override
  Widget build(BuildContext context) {
    final fighter = this.fighter;
    if (fighter == null || !fighter.isActive) return const SizedBox.shrink();
    if (battle.isMelee) return MeleeBadge(damage: battle.meleeDamage + fighter.power, haste: fighter.haste);

    final weapon = fighter.primary;
    return weapon == null ? const SizedBox.shrink() : PrimaryWeaponBadge(weapon: weapon, power: fighter.badgePower);
  }
}
