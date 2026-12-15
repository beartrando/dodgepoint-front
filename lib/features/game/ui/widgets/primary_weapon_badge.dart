import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Значок основного оружия участника (DODGEPOINT-38) у правого стика.
/// Шкал заряда и слотов второстепенного оружия нет (TASK-61).
class PrimaryWeaponBadge extends StatelessWidget {
  final BattleWeapon weapon;

  const PrimaryWeaponBadge({super.key, required this.weapon});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: WeaponGlyph(
        weapon.pattern,
        key: const ValueKey('weaponPrimary'),
        color: WeaponVisuals.role(WeaponRole.primary),
        size: 22,
      ),
    );
  }
}
