import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/features/history/infrastructure/history_client.dart';
import 'package:front/features/history/ui/exit_reason_text.dart';
import 'package:front/features/profile/providers/profile_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

final battleDetailsProvider = FutureProvider.autoDispose
    .family<BattleDetails?, String>(
      (ref, battleId) => ref.watch(historyClientProvider).details(battleId),
    );

/// Участники боя (TASK-59): ник, счётчики, итог. Боты не выделяются.
class BattleDetailsScreen extends ConsumerWidget {
  final String battleId;

  const BattleDetailsScreen({super.key, required this.battleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final details = ref.watch(battleDetailsProvider(battleId));

    return Scaffold(
      appBar: AppBar(title: Text(s.detailsTitle)),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(battleDetailsProvider(battleId)),
            child: Text(s.retry),
          ),
        ),
        data: (d) => d == null
            ? Center(child: Text(s.historyEmpty))
            : SingleChildScrollView(
                child: DataTable(
                  columnSpacing: 16,
                  columns: [
                    DataColumn(label: Text(s.detailsPlayer)),
                    DataColumn(label: Text(s.historyDealt), numeric: true),
                    DataColumn(label: Text(s.historyTaken), numeric: true),
                    DataColumn(
                      label: Text(s.historyEliminations),
                      numeric: true,
                    ),
                    const DataColumn(label: Text('')),
                  ],
                  rows: [
                    for (final p in d.participants)
                      DataRow(
                        key: ValueKey('participant-${p.profileId}'),
                        cells: [
                          DataCell(_Nickname(p.profileId)),
                          DataCell(Text('${p.hitsDealt}')),
                          DataCell(Text('${p.hitsTaken}')),
                          DataCell(Text('${p.eliminations}')),
                          DataCell(
                            Text(
                              ExitReasonText.label(s, p.exitReason),
                              style: TextStyle(
                                color: ExitReasonText.color(p.exitReason),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Ник участника; пока профиль не загружен или недоступен — начало id.
class _Nickname extends ConsumerWidget {
  final String profileId;

  const _Nickname(this.profileId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider(ProfileId(profileId)));
    final fallback = profileId.length > 8
        ? profileId.substring(0, 8)
        : profileId;

    return Text(profile.valueOrNull?.nickname.value ?? fallback);
  }
}
