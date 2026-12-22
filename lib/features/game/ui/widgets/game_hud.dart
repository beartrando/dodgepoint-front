import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Верхняя панель: назад, число игроков на арене, рейтинг, жизни; под ней справа —
/// [standing]. Таймера до конца боя нет (TASK-147).
class GameHud extends StatelessWidget {
  final int players;
  final double lives;
  final VoidCallback onBack;

  /// Показать/скрыть таблицу рейтинга (DODGEPOINT-19).
  final VoidCallback onRating;

  /// Место в рейтинге и лидер (TASK-122).
  final Widget? standing;

  const GameHud({
    super.key,
    required this.players,
    required this.lives,
    required this.onBack,
    required this.onRating,
    this.standing,
  });

  /// Жизни (TASK-146): целые — как есть, дробные — до десятых вверх: 9⅔ → 9.7, живой с крохой — 0.1.
  static String livesText(double lives) {
    final tenths = (lives * 10 - 1e-6).ceil().clamp(0, 1 << 31);
    return tenths % 10 == 0 ? '${tenths ~/ 10}' : '${tenths ~/ 10}.${tenths % 10}';
  }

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: onBack,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.of(context).gamePlayers(players),
                      style: style,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    key: const ValueKey('ratingButton'),
                    icon: const Icon(Icons.leaderboard, color: Colors.white),
                    tooltip: S.of(context).gameRating,
                    onPressed: onRating,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.favorite, color: GamePalette.pickup),
                  const SizedBox(width: 6),
                  Text(livesText(lives), key: const ValueKey('lives'), style: style),
                  const SizedBox(width: 12),
                ],
              ),
              if (standing case final standing?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Align(alignment: AlignmentDirectional.centerEnd, child: standing),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
