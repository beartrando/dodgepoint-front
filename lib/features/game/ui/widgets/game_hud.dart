import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Верхняя панель: назад, число игроков на арене, рейтинг, переключатель вида, жизни.
class GameHud extends StatelessWidget {
  final int players;
  final int lives;
  final VoidCallback onBack;

  /// Текущий вид: true — мир вращается (цель вверху), false — север вверху.
  final bool rotatingView;
  final VoidCallback onToggleView;

  /// Показать/скрыть таблицу рейтинга (DODGEPOINT-19).
  final VoidCallback onRating;

  const GameHud({
    super.key,
    required this.players,
    required this.lives,
    required this.onBack,
    required this.rotatingView,
    required this.onToggleView,
    required this.onRating,
  });

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      shadows: [Shadow(blurRadius: 4, color: Colors.black)],
    );
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBack,
              ),
              const SizedBox(width: 8),
              Text(S.of(context).gamePlayers(players), style: style),
              const Spacer(),
              IconButton(
                key: const ValueKey('ratingButton'),
                icon: const Icon(Icons.leaderboard, color: Colors.white),
                tooltip: S.of(context).gameRating,
                onPressed: onRating,
              ),
              IconButton(
                // Иконка показывает текущий вид; нажатие переключает на другой.
                icon: Icon(rotatingView ? Icons.screen_rotation_alt : Icons.navigation, color: Colors.white),
                tooltip: rotatingView ? S.of(context).gameViewNorthUp : S.of(context).gameViewRotating,
                onPressed: onToggleView,
              ),
              const SizedBox(width: 8),
              const Icon(Icons.favorite, color: GamePalette.pickup),
              const SizedBox(width: 6),
              Text('$lives', style: style),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
