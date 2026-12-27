import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Действующие бонусы игрока (DODGEPOINT-37): значок, оставшиеся секунды,
/// у щита — сколько попаданий ещё поглотит (мечнику щит не тратится, TASK-236). Цвет рамки — редкость.
class EffectsBar extends StatelessWidget {
  final List<BattleEffect> effects;
  final DateTime now;

  /// Мечнику «взрыв» — временные «мечи» (TASK-178).
  final bool swordsman;

  const EffectsBar({super.key, required this.effects, required this.now, this.swordsman = false});

  @override
  Widget build(BuildContext context) {
    final active = effects.where((e) => e.remaining(now) > 0).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    const style = TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600);
    return IgnorePointer(
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final effect in active)
            Container(
              key: ValueKey('effect-${effect.kind.name}'),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0x99000000),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BonusVisuals.rarity(effect.rarity), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (swordsman && effect.kind == BonusKind.blast)
                    WeaponGlyph(WeaponPattern.unknown, color: WeaponVisuals.role(WeaponRole.primary), size: 16, swords: true)
                  else
                    BonusIcon(effect.kind, size: 16, swordsman: swordsman),
                  const SizedBox(width: 4),
                  Text(
                    effect.kind == BonusKind.shield && !swordsman
                        ? '×${effect.charges} ${effect.remaining(now).ceil()}'
                        : '${effect.remaining(now).ceil()}',
                    style: style,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
