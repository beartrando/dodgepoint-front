import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Итог для игрока: выбыл или битва закончилась. «Заново» — подбор новой битвы.
class GameOverPanel extends StatelessWidget {
  final String title;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const GameOverPanel({
    super.key,
    required this.title,
    required this.onRestart,
    required this.onExit,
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
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton(onPressed: onRestart, child: Text(s.gameRestart)),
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
