import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Верхняя панель: назад, число игроков на арене, сколько осталось до конца боя
/// (TASK-121), рейтинг, жизни; под ней справа — [standing].
class GameHud extends StatelessWidget {
  final int players;
  final int lives;
  final VoidCallback onBack;

  /// Показать/скрыть таблицу рейтинга (DODGEPOINT-19).
  final VoidCallback onRating;

  /// Секунд до конца боя; 0 — бой без ограничения, счётчика нет.
  final int timeLeft;

  /// Место в рейтинге и лидер (TASK-122).
  final Widget? standing;

  const GameHud({
    super.key,
    required this.players,
    required this.lives,
    required this.onBack,
    required this.onRating,
    this.timeLeft = 0,
    this.standing,
  });

  /// 14:05
  static String clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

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
                  if (timeLeft > 0)
                    Text(
                      clock(timeLeft),
                      key: const ValueKey('timeLeft'),
                      style: style.copyWith(
                        color: timeLeft <= 30 ? GamePalette.pickup : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                  Text('$lives', style: style),
                  const SizedBox(width: 12),
                ],
              ),
              if (standing case final standing?)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: standing,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
