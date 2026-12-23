import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Кнопка апгрейда над правым стиком (TASK-179): набрано 6 полных рядов — «мечи» навсегда.
class UpgradeButton extends StatelessWidget {
  final VoidCallback onPressed;

  const UpgradeButton({super.key, required this.onPressed});

  /// Отступ снизу: сразу над кругом правого стика (VirtualJoystick — в [zoneHeight],
  /// круг радиусом 56 с центром на 67,5 % высоты).
  static double bottom(double zoneHeight) => zoneHeight * 0.325 + 56 + 20;

  @override
  Widget build(BuildContext context) {
    final gold = WeaponVisuals.role(WeaponRole.primary);

    return ElevatedButton.icon(
      key: const ValueKey('upgradeButton'),
      onPressed: onPressed,
      icon: WeaponGlyph(WeaponPattern.unknown, color: const Color(0xFF10161F), size: 24, swords: true),
      label: Text(
        S.of(context).gameUpgrade,
        maxLines: 1,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: const Color(0xFF10161F),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        elevation: 6,
      ),
    );
  }
}
