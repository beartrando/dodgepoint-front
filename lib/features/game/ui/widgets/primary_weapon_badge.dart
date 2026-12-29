import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Значок основного оружия участника (DODGEPOINT-38) рядом с жизнями и сила
/// оружия (TASK-56): у стрелка — выстрелов за цикл (TASK-65), у мечника — мечей (1 + сила).
/// Шкал заряда и слотов второстепенного оружия нет (TASK-61).
class PrimaryWeaponBadge extends StatelessWidget {
  final BattleWeapon weapon;
  final int power;

  const PrimaryWeaponBadge({super.key, required this.weapon, this.power = 0});

  @override
  Widget build(BuildContext context) {
    final color = WeaponVisuals.role(WeaponRole.primary);

    return IgnorePointer(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeaponGlyph(
            weapon.pattern,
            key: const ValueKey('weaponPrimary'),
            color: color,
            size: 22,
            swords: weapon.isSwords,
          ),
          const SizedBox(width: 4),
          Text(
            '${1 + power}',
            key: const ValueKey('weaponPower'),
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700, shadows: const [Shadow(blurRadius: 4, color: Color(0xFF000000))]),
          ),
        ],
      ),
    );
  }
}
