import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/food_log/entities/food_log.dart';
import 'package:front/features/history/providers/history_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('История')),
      body: historyAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(child: Text('Нет данных'));
          }

          final grouped = <String, List<FoodLog>>{};
          for (final log in logs) {
            final key = '${log.date.day}.${log.date.month}.${log.date.year}';
            grouped.putIfAbsent(key, () => []).add(log);
          }

          return ListView(
            children: grouped.entries.map((entry) {
              final dayLogs = entry.value;
              final totalCalories = dayLogs.fold<double>(0, (s, l) => s + l.calories);
              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Ккал: ${totalCalories.toStringAsFixed(0)}'),
                      const SizedBox(height: 8),
                      ...dayLogs.map(
                        (l) => Text('${l.productName} — ${l.weight.toStringAsFixed(0)} г, ${l.calories.toStringAsFixed(0)} ккал'),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
      ),
    );
  }
}
