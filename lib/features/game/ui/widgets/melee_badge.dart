import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart' show BonusKind, WeaponPattern;
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Урон удара в ближнем бою (TASK-262), с усилениями, и насколько чаще удары.
class MeleeBadge extends StatelessWidget {
  final int damage;

  /// Во сколько раз чаще обычного удары (TASK-281).
  final double haste;

  const MeleeBadge({super.key, required this.damage, this.haste = 1});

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
        if (haste > 1) ...[
          const SizedBox(width: 8),
          Icon(BonusVisuals.icon(BonusKind.haste), color: Colors.white, size: 18),
          Text(
            '+${((haste - 1) * 100).round()}%',
            key: const ValueKey('meleeHaste'),
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
          ),
        ],
      ],
    ),
  );
}
