import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// За кем наблюдает зритель и кнопки «предыдущий» / «следующий» (TASK-99).
class SpectatorBar extends StatelessWidget {
  final String name;

  /// Оружие того, за кем наблюдаем, и его сила — число мечей (TASK-119).
  final BattleWeapon? weapon;
  final int power;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const SpectatorBar({
    super.key,
    required this.name,
    required this.onPrevious,
    required this.onNext,
    this.weapon,
    this.power = 0,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            // Стрелки не отражаются в языках с письмом справа налево
            textDirection: TextDirection.ltr,
            children: [
              IconButton.filledTonal(
                key: const ValueKey('watchPrevious'),
                icon: const Icon(Icons.chevron_left),
                iconSize: 36,
                tooltip: s.watchPrevious,
                onPressed: onPrevious,
              ),
              SizedBox(
                width: 160,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                      ),
                    ),
                    if (weapon case final weapon?) PrimaryWeaponBadge(weapon: weapon, power: power),
                  ],
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('watchNext'),
                icon: const Icon(Icons.chevron_right),
                iconSize: 36,
                tooltip: s.watchNext,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
