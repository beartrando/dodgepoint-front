import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Верхняя панель: назад, число игроков на арене, рейтинг, жизни; под ней справа —
/// [standing]. Сколько осталось до конца — только в бою, у которого он есть (TASK-262).
class GameHud extends StatelessWidget {
  final int players;
  final double lives;
  final VoidCallback onBack;

  /// Показать/скрыть таблицу рейтинга (DODGEPOINT-19).
  final VoidCallback onRating;

  /// Ближайшие к победе и сам игрок (TASK-184).
  final Widget? standing;

  /// Сколько осталось до конца боя, мс; 0 — бой бесконечный.
  final int remainingMs;

  const GameHud({
    super.key,
    required this.players,
    required this.lives,
    required this.onBack,
    required this.onRating,
    this.standing,
    this.remainingMs = 0,
  });

  static String clock(int ms) {
    final seconds = (ms / 1000).ceil();
    return '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';
  }

  /// Жизни (TASK-146) — целым числом, вверх (TASK-159): 9⅔ → 10, живой с крохой — 1, как BattleParticipant.lives на сервере.
  static String livesText(double lives) => '${(lives - 1e-6).ceil().clamp(0, 1 << 31)}';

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
                  if (remainingMs > 0) ...[
                    const Icon(Icons.timer_outlined, color: Colors.white, size: 20),
                    const SizedBox(width: 4),
                    Text(clock(remainingMs), key: const ValueKey('battleClock'), style: style),
                  ],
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
