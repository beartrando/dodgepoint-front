import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/features/history/infrastructure/history_client.dart';
import 'package:front/features/history/ui/exit_reason_text.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// История боёв игрока (TASK-59): последние бои, новые сверху, подгрузка при
/// прокрутке; тап — участники боя. Тренировки сервер не отдаёт.
class BattleHistoryScreen extends ConsumerStatefulWidget {
  const BattleHistoryScreen({super.key});

  @override
  ConsumerState<BattleHistoryScreen> createState() =>
      _BattleHistoryScreenState();
}

class _BattleHistoryScreenState extends ConsumerState<BattleHistoryScreen> {
  final List<BattleHistoryEntry> _items = [];
  final _scroll = ScrollController();
  DateTime? _nextBefore;
  bool _loading = false;
  bool _done = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) _load();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading || _done) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(historyClientProvider)
          .history(before: _nextBefore);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _nextBefore = page.nextBefore;
        _done = page.nextBefore == null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.historyTitle)),
      body: _body(s),
    );
  }

  Widget _body(S s) {
    if (_items.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty && _error != null) {
      return Center(
        child: TextButton(
          key: const Key('historyRetry'),
          onPressed: _load,
          child: Text(s.retry),
        ),
      );
    }
    if (_items.isEmpty && _done) {
      return Center(
        child: Text(s.historyEmpty, key: const Key('historyEmpty')),
      );
    }

    return ListView.separated(
      controller: _scroll,
      itemCount: _items.length + (_done ? 0 : 1),
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        if (i == _items.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: _error != null
                  ? TextButton(onPressed: _load, child: Text(s.retry))
                  : const CircularProgressIndicator(),
            ),
          );
        }
        return BattleHistoryTile(entry: _items[i]);
      },
    );
  }
}

/// Строка истории: дата, длительность, участники, итог, счётчики.
class BattleHistoryTile extends StatelessWidget {
  final BattleHistoryEntry entry;

  const BattleHistoryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final local = entry.startedAt.toLocal();
    final date = MaterialLocalizations.of(context).formatShortDate(local);
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(local));
    final color = ExitReasonText.color(entry.exitReason);

    return ListTile(
      key: ValueKey('history-${entry.battleId}'),
      onTap: () => Navigator.pushNamed(
        context,
        '/history/details',
        arguments: entry.battleId,
      ),
      title: Text(
        '$date $time · ${ExitReasonText.duration(s, entry.duration)}',
      ),
      subtitle: Text(
        '${s.historyParticipants(entry.participants)} · '
        '${s.historyDealt} ${entry.hitsDealt} · ${s.historyTaken} ${entry.hitsTaken} · '
        '${s.historyEliminations} ${entry.eliminations}',
      ),
      trailing: Text(
        ExitReasonText.label(s, entry.exitReason),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
