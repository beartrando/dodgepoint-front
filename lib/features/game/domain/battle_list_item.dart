/// Активный бой в списке (TASK-100).
class BattleListItem {
  final String id;

  /// Арена с колонной в центре (TASK-98).
  final bool hasColumn;
  final int players;
  final int bots;

  /// Мест в бою.
  final int size;

  const BattleListItem({
    required this.id,
    required this.hasColumn,
    required this.players,
    required this.bots,
    required this.size,
  });

  /// Все в бою: игроки и боты.
  int get participants => players + bots;

  bool get isFull => participants >= size;
}
