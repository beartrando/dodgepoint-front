import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/features/history/infrastructure/history_client.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Статистика игрока в профиле (TASK-59). Ошибка загрузки — блок не показывается.
class PlayerStatsCard extends ConsumerWidget {
  const PlayerStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(playerStatsProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (stats) => PlayerStatsView(stats: stats),
        );
  }
}

class PlayerStatsView extends StatelessWidget {
  final PlayerStats stats;

  const PlayerStatsView({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget row(String label, int value, String key) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '$value',
            key: ValueKey(key),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.statsTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            row(s.statsBattles, stats.battles, 'statsBattles'),
            row(s.statsSurvived, stats.survived, 'statsSurvived'),
            row(s.statsEliminations, stats.eliminations, 'statsEliminations'),
            row(s.statsHitsDealt, stats.hitsDealt, 'statsHitsDealt'),
            row(s.statsHitsTaken, stats.hitsTaken, 'statsHitsTaken'),
            if (stats.bestBattleId.isNotEmpty)
              TextButton(
                key: const Key('statsBest'),
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/history/details',
                  arguments: stats.bestBattleId,
                ),
                child: Text(s.statsBest(stats.bestEliminations)),
              ),
          ],
        ),
      ),
    );
  }
}
