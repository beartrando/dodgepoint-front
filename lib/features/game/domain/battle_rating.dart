/// Строка рейтинга битвы (DODGEPOINT-19). Места раздаёт сервер (battle, TASK-237): строки приходят
/// по порядку. Вышел или выбыл — строки нет; свою фронт держит и после выбывания — с последним
/// счётом и [out].
class BattleRatingRow {
  final String profileId;

  /// Сколько предметов: рук или мечей.
  final int items;

  /// «Мечи» навсегда.
  final bool blades;

  /// Исходящие попадания.
  final int hitsDealt;

  /// Входящие попадания.
  final int hitsTaken;

  /// Сколько участников выбил.
  final int eliminations;

  /// Выбыл: сервер строку больше не присылает, показан последний счёт.
  final bool out;

  const BattleRatingRow({
    required this.profileId,
    this.items = 0,
    this.blades = false,
    this.hitsDealt = 0,
    this.hitsTaken = 0,
    this.eliminations = 0,
    this.out = false,
  });

  BattleRatingRow asOut() => BattleRatingRow(
    profileId: profileId,
    items: items,
    blades: blades,
    hitsDealt: hitsDealt,
    hitsTaken: hitsTaken,
    eliminations: eliminations,
    out: true,
  );
}

/// Рейтинг битвы: строки по местам; [isFinal] — битва завершена, больше не изменится.
class BattleRating {
  final List<BattleRatingRow> rows;
  final bool isFinal;

  const BattleRating(this.rows, {this.isFinal = false});
}
