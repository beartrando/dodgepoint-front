import 'package:front/features/game/domain/battle_state.dart';

/// Ряд мечей по правилам боя, у владельца начального размера (TASK-252).
class SwordRowShape {
  final int capacity;
  final double hilt;
  final double length;
  final double reach;
  final double spin;

  const SwordRowShape({this.capacity = 0, this.hilt = 0, this.length = 0, this.reach = 0, this.spin = 0});
}

/// Постоянное для боя (TASK-252): приходит со свойствами битвы, в снимках этого нет.
class BattleArena {
  final double radius;

  /// Колонна в центре; 0 — нет.
  final double columnRadius;
  final List<BattleColumn> columns;

  /// Место, радиус и полная прочность баз; сколько осталось — в снимке.
  final List<BattleBase> bases;
  final double swordLength;
  final double swordRadius;
  final List<SwordRowShape> swordRows;

  /// Ближний бой (TASK-262): конус обзора, градусы (0 — обычный бой), урон без усилений и через сколько секунд
  /// возвращается выбывший.
  final double viewAngle;

  /// Свечение щитов меняется на числах Фибоначчи, умноженных на это (TASK-291).
  final double shieldGlow;

  /// Свечение клинка (TASK-297) — так же, по числу «скоростей»; одна «скорость» чаще обычного на [hasteStep].
  final double hasteGlow;
  final double hasteStep;

  /// Круг видимости вокруг бойца (TASK-307), в его радиусах; 0 — его нет.
  final double sight;
  final int meleeDamage;
  final double respawnDelay;

  /// Не та, что у снимка, — параметры боя сменили, свойства нужно перечитать.
  final int version;

  const BattleArena({
    this.radius = 0,
    this.columnRadius = 0,
    this.columns = const [],
    this.bases = const [],
    this.swordLength = 0,
    this.swordRadius = 0,
    this.swordRows = const [],
    this.viewAngle = 0,
    this.shieldGlow = 1,
    this.hasteGlow = 1,
    this.hasteStep = 0,
    this.sight = 0,
    this.meleeDamage = 0,
    this.respawnDelay = 0,
    this.version = 0,
  });
}
