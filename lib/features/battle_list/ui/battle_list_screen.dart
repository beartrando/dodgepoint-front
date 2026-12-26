import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/battle_list/ui/arena_icon.dart';
import 'package:front/features/game/domain/battle_list_item.dart';
import 'package:front/features/game/infrastructure/api/battle_client_provider.dart';
import 'package:front/features/game/ui/widgets/maintenance_banner.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/server_status/server_banner.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// Активные бои (TASK-100): смотреть, присоединиться или создать свой — с ботами или без.
/// Пасхалка: [secretTaps] быстрых нажатий на заголовок переключают список на приватные
/// бои и обратно; приватный можно только смотреть.
class BattleListScreen extends ConsumerStatefulWidget {
  static const int secretTaps = 7;

  /// Пауза между нажатиями дольше этой — счёт заново.
  static const Duration tapGap = Duration(milliseconds: 600);

  static const Duration refreshInterval = Duration(seconds: 3);

  const BattleListScreen({super.key});

  @override
  ConsumerState<BattleListScreen> createState() => _BattleListScreenState();
}

class _BattleListScreenState extends ConsumerState<BattleListScreen> {
  List<BattleListItem>? _items;
  bool _maintenance = false;
  bool _failed = false;
  bool _private = false;
  int _taps = 0;
  Timer? _tapReset;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _refresh = Timer.periodic(BattleListScreen.refreshInterval, (_) {
      // Поверх открыт бой — список не нужен.
      if (ModalRoute.of(context)?.isCurrent ?? true) unawaited(_load());
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _tapReset?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final private = _private;

    try {
      final list = await ref.read(battleClientProvider).list(private: private);
      if (!mounted || private != _private) return;
      setState(() {
        _items = list.items;
        _maintenance = list.maintenance;
        _failed = false;
      });
    } catch (_) {
      if (mounted && private == _private) setState(() => _failed = true);
    }
  }

  void _onTitleTap() {
    _tapReset?.cancel();

    if (++_taps < BattleListScreen.secretTaps) {
      _tapReset = Timer(BattleListScreen.tapGap, () => _taps = 0);
      return;
    }

    _taps = 0;
    setState(() {
      _private = !_private;
      _items = null;
      _failed = false;
    });
    unawaited(_load());
  }

  Future<void> _open(String route, [String? battleId]) async {
    await Navigator.pushNamed(context, route, arguments: battleId);
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final online = ref.watch(serverStatusProvider) == ServerState.online;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          key: const Key('battleListTitle'),
          behavior: HitTestBehavior.opaque,
          onTap: _onTitleTap,
          child: Text(_private ? s.battleListPrivateTitle : s.battleListTitle),
        ),
      ),
      body: Column(
        children: [
          if (_maintenance) const Padding(padding: EdgeInsets.only(top: 2), child: MaintenanceBanner()),
          const ServerBanner(),
          Expanded(child: _body(s)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _create(s, 'createWithBots', s.battleCreateWithBots, '/battle/create', noBots: false, online: online)),
              const SizedBox(width: 12),
              Expanded(child: _create(s, 'createNoBots', s.battleCreateNoBots, '/battle/create-no-bots', noBots: true, online: online)),
            ],
          ),
        ),
      ),
    );
  }

  /// Создать бой можно, только если свободного такого же нет (TASK-210); решает сервер. Среди
  /// приватных боёв свободных публичных не видно — кнопка активна.
  Widget _create(S s, String key, String label, String route, {required bool noBots, required bool online}) {
    final free = !_private && BattleList.hasFree(_items ?? const [], noBots: noBots);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          key: Key(key),
          onPressed: online && !free ? () => _open(route) : null,
          child: Text(label, textAlign: TextAlign.center),
        ),
        if (free)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(s.battleFreeExists, key: Key('$key-free'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ),
      ],
    );
  }

  Widget _body(S s) {
    final items = _items;

    if (items == null) {
      return Center(
        child: _failed
            ? TextButton(key: const Key('battleListRetry'), onPressed: _load, child: Text(s.retry))
            : const CircularProgressIndicator(),
      );
    }
    if (items.isEmpty) return Center(child: Text(s.battleListEmpty, key: const Key('battleListEmpty')));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) => _tile(s, items[i]),
      ),
    );
  }

  Widget _tile(S s, BattleListItem item) {
    final elapsed = item.elapsed(DateTime.now());

    return Padding(
      key: ValueKey('battle-${item.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ArenaIcon(arena: item.arena),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(s.battleListSeats(item.participants, item.size))),
                    // Бой с базами (TASK-209): значок и число команд.
                    if (item.teams > 0) ...[
                      const SizedBox(width: 12),
                      const Icon(Icons.fort, size: 16),
                      const SizedBox(width: 4),
                      Text('${item.teams}', key: ValueKey('teams-${item.id}')),
                    ],
                    // Сколько бой идёт (TASK-147); обновляется вместе со списком.
                    if (elapsed != null) ...[
                      const SizedBox(width: 12),
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        BattleListItem.clock(elapsed),
                        key: ValueKey('elapsed-${item.id}'),
                        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      key: ValueKey('watch-${item.id}'),
                      onPressed: () => _open(_private ? '/battle/watch-private' : '/battle/watch', item.id),
                      child: Text(s.battleWatch),
                    ),
                    if (!_private)
                      FilledButton(
                        key: ValueKey('join-${item.id}'),
                        onPressed: item.isFull ? null : () => _open('/battle/join', item.id),
                        child: Text(s.battleJoin),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
