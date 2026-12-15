/// Как участник закончил бой (TASK-58/59). [inBattle] — ещё в бою.
enum ExitReason {
  inBattle,
  eliminated,
  left,
  disconnected,
  idle,
  notStarted,
  battleFinished,
}

/// Бой в истории игрока (TASK-59).
class BattleHistoryEntry {
  final String battleId;
  final DateTime startedAt;
  final Duration duration;
  final int participants;
  final ExitReason exitReason;
  final int hitsDealt;
  final int hitsTaken;
  final int eliminations;

  const BattleHistoryEntry({
    required this.battleId,
    required this.startedAt,
    required this.duration,
    required this.participants,
    required this.exitReason,
    required this.hitsDealt,
    required this.hitsTaken,
    required this.eliminations,
  });
}

/// Страница истории; [nextBefore] null — дальше пусто.
class BattleHistoryPage {
  final List<BattleHistoryEntry> items;
  final DateTime? nextBefore;

  const BattleHistoryPage(this.items, this.nextBefore);
}

/// Участник в деталях боя. Боты не выделяются.
class BattleDetailsParticipant {
  final String profileId;
  final int hitsDealt;
  final int hitsTaken;
  final int eliminations;
  final ExitReason exitReason;

  const BattleDetailsParticipant({
    required this.profileId,
    required this.hitsDealt,
    required this.hitsTaken,
    required this.eliminations,
    required this.exitReason,
  });
}

class BattleDetails {
  final String battleId;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final List<BattleDetailsParticipant> participants;

  const BattleDetails({
    required this.battleId,
    required this.startedAt,
    required this.finishedAt,
    required this.participants,
  });
}

/// Статистика игрока по всем боям без тренировок.
class PlayerStats {
  final int battles;
  final int survived;
  final int eliminations;
  final int hitsDealt;
  final int hitsTaken;
  final int bestEliminations;
  final String bestBattleId;

  const PlayerStats({
    this.battles = 0,
    this.survived = 0,
    this.eliminations = 0,
    this.hitsDealt = 0,
    this.hitsTaken = 0,
    this.bestEliminations = 0,
    this.bestBattleId = '',
  });
}
