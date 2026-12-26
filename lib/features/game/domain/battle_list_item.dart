/// Арена боя: без колонн, колонна в центре (TASK-98), колонны вразброс (TASK-150).
enum ArenaKind { open, column, columns }

/// Активный бой в списке (TASK-100).
class BattleListItem {
  final String id;

  /// Арена (TASK-98, TASK-150).
  final ArenaKind arena;
  final int players;
  final int bots;

  /// Мест в бою.
  final int size;

  /// Боты в бой не заходят (TASK-210).
  final bool noBots;

  /// Бой с базами (TASK-209): сколько команд; 0 — обычный.
  final int teams;

  /// Когда бой создан (TASK-147); null — сервер не прислал.
  final DateTime? createdAt;

  const BattleListItem({
    required this.id,
    required this.arena,
    required this.players,
    required this.bots,
    required this.size,
    this.noBots = false,
    this.teams = 0,
    this.createdAt,
  });

  /// Все в бою: игроки и боты.
  int get participants => players + bots;

  bool get isFull => participants >= size;

  /// Сколько бой идёт к моменту [now] (TASK-147); null — время создания неизвестно.
  Duration? elapsed(DateTime now) {
    final created = createdAt;
    if (created == null) return null;
    final d = now.difference(created);
    return d.isNegative ? Duration.zero : d;
  }

  /// 3:07, 1:02:05.
  static String clock(Duration d) {
    final s = d.inSeconds;
    String two(int v) => v.toString().padLeft(2, '0');
    return s >= 3600 ? '${s ~/ 3600}:${two(s ~/ 60 % 60)}:${two(s % 60)}' : '${s ~/ 60}:${two(s % 60)}';
  }
}

/// Список боёв (TASK-100) и идёт ли выкладка сервиса (TASK-156).
class BattleList {
  final List<BattleListItem> items;
  final bool maintenance;

  const BattleList(this.items, {this.maintenance = false});

  /// Есть бой с местами — такой же, с ботами или без (TASK-210): новый создать нельзя.
  /// Бой с базами (TASK-209) — другой режим и обычному не мешает.
  static bool hasFree(Iterable<BattleListItem> items, {required bool noBots}) =>
      items.any((item) => !item.isFull && item.teams == 0 && item.noBots == noBots);
}
