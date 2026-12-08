/// Строка рейтинга битвы (DODGEPOINT-19): счётчики участника за сессию в битве.
/// Считает engine; вышел или выбыл — строки нет, вернулся — с нулями. Свою
/// строку фронт держит и после выбывания — с последним счётом и [out].
class BattleRatingRow {
  final String profileId;

  /// Исходящие попадания.
  final int hitsDealt;

  /// Входящие попадания.
  final int hitsTaken;

  /// Сколько участников выбил.
  final int eliminations;

  /// Выбыл: engine строку больше не присылает, показан последний счёт.
  final bool out;

  const BattleRatingRow({
    required this.profileId,
    this.hitsDealt = 0,
    this.hitsTaken = 0,
    this.eliminations = 0,
    this.out = false,
  });

  BattleRatingRow asOut() => BattleRatingRow(
        profileId: profileId,
        hitsDealt: hitsDealt,
        hitsTaken: hitsTaken,
        eliminations: eliminations,
        out: true,
      );

  /// Порядок в таблице: по исходящим попаданиям по убыванию, при равенстве —
  /// по выбиваниям по убыванию, затем по входящим по возрастанию; дальше —
  /// по profileId, чтобы строки не прыгали между обновлениями.
  static List<BattleRatingRow> sorted(Iterable<BattleRatingRow> rows) {
    return rows.toList()
      ..sort((a, b) {
        final byDealt = b.hitsDealt.compareTo(a.hitsDealt);
        if (byDealt != 0) return byDealt;
        final byEliminations = b.eliminations.compareTo(a.eliminations);
        if (byEliminations != 0) return byEliminations;
        final byTaken = a.hitsTaken.compareTo(b.hitsTaken);
        if (byTaken != 0) return byTaken;
        return a.profileId.compareTo(b.profileId);
      });
  }
}
