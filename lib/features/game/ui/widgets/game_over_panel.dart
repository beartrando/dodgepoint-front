import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Итог для игрока: выбыл или битва закончилась, под заголовком — рейтинг битвы
/// ([rating], если передан). «Заново» — подбор новой битвы, «Смотреть» —
/// наблюдать за идущей.
class GameOverPanel extends StatelessWidget {
  final String title;

  /// null — без кнопки «Заново».
  final VoidCallback? onRestart;
  final VoidCallback onExit;

  /// Смотреть бой дальше (TASK-113); null — без кнопки: бой закончился.
  final VoidCallback? onWatch;

  /// Таблица рейтинга битвы (DODGEPOINT-19); null — без неё.
  final Widget? rating;

  const GameOverPanel({
    super.key,
    required this.title,
    required this.onRestart,
    required this.onExit,
    this.rating,
    this.onWatch,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                if (rating != null) ...[
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 420,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                    ),
                    child: rating,
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    if (onRestart != null) ElevatedButton(onPressed: onRestart, child: Text(s.gameRestart)),
                    if (onWatch != null) OutlinedButton(onPressed: onWatch, child: Text(s.battleWatch)),
                    OutlinedButton(onPressed: onExit, child: Text(s.gameBackToLobby)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
