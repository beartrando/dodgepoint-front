import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart' show WeaponPattern;
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Урон удара в ближнем бою (TASK-262), с усилениями.
class MeleeBadge extends StatelessWidget {
  final int damage;

  const MeleeBadge({super.key, required this.damage});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const WeaponGlyph(WeaponPattern.unknown, color: Colors.white, size: 22, swords: true),
        const SizedBox(width: 4),
        Text(
          '$damage',
          key: const ValueKey('meleeDamage'),
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
        ),
      ],
    ),
  );
}
