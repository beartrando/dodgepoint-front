import 'dart:math' as math;

import 'package:front/features/game/domain/vec2.dart';

/// Стадия битвы. Битва стартует, когда набралось достаточно участников,
/// и дальше идёт, пока в ней есть активные участники.
enum BattleStatus { unknown, created, matched, ready, started, finished, cancelled, timeout }

/// Состояние участника.
enum ParticipantState { unknown, active, eliminated, left }

/// Паттерн стрельбы оружия (DODGEPOINT-38); каждый выпускает один снаряд (TASK-239).
enum WeaponPattern { unknown, single, laser, spiral, wave }

/// Роль оружия: основное — автоогонь. Второстепенного нет (TASK-61).
enum WeaponRole { unknown, primary }

/// Бонус из лутбокса.
/// weaponBoost (TASK-56) — усиление оружия: +1 сила (стрелку +1 урон снаряда, мечнику +1 меч).
enum BonusKind {
  unknown,
  heart,
  speed,
  fireRate,
  shield,
  multishot,
  blast,
  magnet,
  weaponBoost,

  /// «+1» со сломанного меча (TASK-178).
  sword,

  /// Shadow Commandos Zone (TASK-281): шире обзор, невидимость, рывок, чутьё, капкан, чаще удары.
  view,
  invisibility,
  dash,
  sense,
  trap,
  haste,

  /// Ловушка-вспышка (TASK-290): не лутбокс; эффект — бойца видят все.
  reveal,
}

/// Тип оружия (TASK-56): стрельба паттерном или вращающиеся мечи.
enum WeaponType { shooting, swords }

/// Редкость лутбокса и бонуса.
enum Rarity { unknown, common, rare, epic }

/// Оружие: паттерн и редкость; у мечей (TASK-56) паттерна нет.
class BattleWeapon {
  final WeaponPattern pattern;
  final Rarity rarity;
  final WeaponType type;

  const BattleWeapon(this.pattern, [this.rarity = Rarity.common, this.type = WeaponType.shooting]);

  bool get isSwords => type == WeaponType.swords;
}

/// Вид «мечей» (TASK-141): камень бьёт ножницы, ножницы — бумагу, бумага — камень;
/// blade — «мечи» (TASK-178): вдвое сильнее всех трёх.
enum SwordSkin {
  rock,
  scissors,
  paper,
  blade;

  bool beats(SwordSkin other) => switch (this) {
    rock => other == scissors,
    scissors => other == paper,
    paper => other == rock,
    blade => other != blade,
  };
}

/// Сила рук участника против того, чьими глазами смотрит экран (TASK-216): от неё цвет рук.
/// equal — свои и того же вида; minor — любые руки для игрока на мечах (TASK-222).
enum HandPower {
  weaker,
  equal,
  stronger,
  minor;

  /// [me] — сам игрок, у зрителя — тот, за кем он наблюдает; нет — сравнивать не с чем.
  static HandPower of(SwordSkin skin, BattleParticipant? me) => switch (me?.skin) {
    SwordSkin.blade when skin != SwordSkin.blade => minor,
    final mine? when mine.beats(skin) => weaker,
    final mine? when skin.beats(mine) => stronger,
    _ => equal,
  };
}

/// Ряд мечей мечника (TASK-135), как прислал сервер. Мечи стоят поровну по кругу от
/// [phase] (у стены — по свободным дугам, считает клиент, как сервер); меч — по радиусу
/// от [hilt] до [hilt] + [length].
class BattleSwordRow {
  final int count;

  /// Мест в ряду; [count] меньше — внешний неполный ряд.
  final int capacity;

  /// Угол ряда на момент снимка, рад.
  final double phase;

  /// Угловая скорость, рад/с; знак — направление.
  final double spin;

  /// Рукоять и длина меча, ед.
  final double hilt;
  final double length;

  /// Раненых мечей.
  final int wounded;

  /// Внешний ряд, который сервер считает поштучно (TASK-169): угол каждого меча на момент
  /// снимка, рад, и его скорость, рад/с (у стены меч отскакивает). Раненые — первые [wounded].
  /// Пусто — мечи поровну по кругу от [phase].
  final List<double> angles;
  final List<double> velocities;

  const BattleSwordRow({
    required this.count,
    this.capacity = 0,
    this.phase = 0,
    this.spin = 0,
    this.hilt = 27,
    this.length = 100,
    this.wounded = 0,
    this.angles = const [],
    this.velocities = const [],
  });
}

/// Действующий бонус участника.
class BattleEffect {
  final BonusKind kind;
  final Rarity rarity;

  /// Когда закончится.
  final DateTime until;

  /// Щит: сколько попаданий ещё поглотит.
  final int charges;

  /// Сила: у обзора — градусов, у чутья — радиус, ед (TASK-281).
  final double strength;

  const BattleEffect({required this.kind, required this.rarity, required this.until, this.charges = 0, this.strength = 0});

  /// Секунд до конца (по часам клиента).
  double remaining(DateTime now) => until.difference(now).inMilliseconds / 1000;
}

/// Участник арены по последнему снимку сервера.
class BattleParticipant {
  final String profileId;
  final ParticipantState state;
  final bool connected;
  final Vec2 position;
  final Vec2 velocity;
  final double radius;
  /// Жизни; дробные (TASK-146): дальние ряды мечей ранят на доли.
  final double lives;
  final DateTime? invulnerableUntil;
  final String? targetId;
  final Vec2 aim;

  /// Номер последнего принятого сервером управляющего пакета этого участника
  /// (BattleMove.seq); 0 — не было. Для своего участника — подтверждение сигнала остановки.
  final int lastIntentSeq;

  /// Действующие бонусы.
  final List<BattleEffect> effects;

  /// Основное оружие — автоогонь (DODGEPOINT-38).
  final BattleWeapon? primary;

  /// Сила оружия (TASK-56): стрелок — урон снаряда 1 + power, мечник — мечей 1 + power.
  final int power;

  /// Ряды мечей мечника от внутреннего к внешнему (TASK-135); у стрелка пусто.
  final List<BattleSwordRow> swords;

  /// Половина толщины хитбокса меча; у стрелка 0.
  final double swordRadius;

  /// Докуда достают мечи от центра (TASK-135); у стрелка 0.
  final double swordReach;

  /// Вид мечей (TASK-125).
  final SwordSkin skin;

  /// Можно сделать апгрейд (TASK-179): показать кнопку.
  final bool canUpgrade;

  /// Доля пути к победе (TASK-184), 0..1: 0,5 — апгрейд, 1 — победа.
  final double victoryProgress;

  /// Команда в бою с базами (TASK-209); 0 — бой без команд.
  final int team;

  /// Сколько раз после гибели появлялся у своей базы (TASK-209): число выросло — игрок перенесён.
  final int respawns;

  /// Дальность выстрела (TASK-248); у мечника 0.
  final double fireRange;

  /// Броня стрелка (TASK-258): куда смотрит середина дуги и её размер, рад; радиус от центра бойца, ед.
  /// Размер 0 — брони нет.
  final double armorAngle;
  final double armorArc;
  final double armorRadius;

  /// Сколько ударов нанёс в ближнем бою (TASK-262); [armorAngle] там — куда боец смотрит.
  final int strikes;

  /// Во сколько раз чаще обычного бьёт (TASK-281).
  final double haste;

  const BattleParticipant({
    required this.profileId,
    required this.state,
    required this.connected,
    required this.position,
    required this.velocity,
    required this.radius,
    required this.lives,
    required this.invulnerableUntil,
    required this.targetId,
    required this.aim,
    this.lastIntentSeq = 0,
    this.effects = const [],
    this.primary,
    this.power = 0,
    this.swords = const [],
    this.swordRadius = 0,
    this.swordReach = 0,
    this.skin = SwordSkin.rock,
    this.canUpgrade = false,
    this.victoryProgress = 0,
    this.team = 0,
    this.respawns = 0,
    this.fireRange = 0,
    this.armorAngle = 0,
    this.armorArc = 0,
    this.armorRadius = 0,
    this.strikes = 0,
    this.haste = 1,
  });

  /// Одна команда с [other]; сам себе — тоже свой.
  bool isFriend(BattleParticipant other) => profileId == other.profileId || team > 0 && team == other.team;

  bool get isSwordsman => primary?.isSwords ?? false;

  /// Сила для значка оружия (он показывает 1 + сила). У мечника — по мечам в рядах:
  /// сила от их числа отстаёт, без мечей значок показывал бы 1 (TASK-131).
  int get badgePower => isSwordsman ? swords.fold(0, (sum, s) => sum + s.count) - 1 : power;

  /// Сколько у бойца «мечей» или других предметов (TASK-187).
  int get itemCount => swords.fold(0, (sum, row) => sum + row.count);

  /// «Мечи» навсегда (TASK-187): путь пройден наполовину, и это не ожидание апгрейда (там ровно
  /// половина). Временные «мечи» сюда не входят, поэтому не по [skin].
  bool get hasPermanentBlades => victoryProgress >= 0.5 && !canUpgrade;

  bool get isActive => state == ParticipantState.active;

  BattleEffect? effect(BonusKind kind) {
    for (final e in effects) {
      if (e.kind == kind) return e;
    }
    return null;
  }

  bool isInvulnerable(DateTime now) => invulnerableUntil != null && now.isBefore(invulnerableUntil!);
}

/// Летящий снаряд: позиция и вектор движения на момент снимка.
class BattleProjectile {
  final String id;
  final String ownerId;
  final Vec2 position;
  final Vec2 velocity;
  final double radius;

  /// Каким паттерном выпущен — вид снаряда.
  final WeaponPattern pattern;

  /// Урон (TASK-56): 1 + сила стрелка.
  final int damage;

  const BattleProjectile({
    required this.id,
    required this.ownerId,
    required this.position,
    required this.velocity,
    required this.radius,
    this.pattern = WeaponPattern.single,
    this.damage = 1,
  });
}

/// Чем убит (TASK-310).
enum KillWeapon { gun, swords, knife }

/// Строка «кто кого убил» (TASK-310).
class BattleKill {
  final int id;
  final String killerId;
  final String victimId;
  final KillWeapon weapon;

  const BattleKill({required this.id, required this.killerId, required this.victimId, required this.weapon});
}

/// Капкан (TASK-281) или ловушка-вспышка (TASK-290) на арене.
class BattleZone {
  final BonusKind kind;
  final String ownerId;
  final Vec2 center;
  final double radius;
  final DateTime until;

  const BattleZone({required this.kind, required this.ownerId, required this.center, required this.radius, required this.until});
}

/// Луч лазера: отрезок from → to шириной width, горит до until.
class BattleBeam {
  final String id;
  final String ownerId;
  final Vec2 from;
  final Vec2 to;
  final double width;
  final DateTime until;
  final int damage;

  const BattleBeam({
    required this.id,
    required this.ownerId,
    required this.from,
    required this.to,
    required this.width,
    required this.until,
    this.damage = 1,
  });
}

/// Лутбокс на карте: содержимое и редкость видны до подбора (DODGEPOINT-38) —
/// бонус (подбирается сам) или оружие с ролью (подбирается тапом).
/// velocity — магнит тянет его к участнику.
class BattlePickup {
  final String id;
  final Vec2 position;
  final double radius;
  final Rarity rarity;
  final Vec2 velocity;
  final BonusKind bonus;
  final WeaponPattern weapon;
  final WeaponRole role;

  /// Оружие-мечи (TASK-56).
  final WeaponType weaponType;

  /// Мечи: камень, ножницы или бумага (TASK-141).
  final SwordSkin swordSkin;

  /// Сколько одинаковых в одном (TASK-191).
  final int count;

  /// Выпал от удара рук об руки (TASK-229) — только для игроков с руками.
  final bool handsOnly;

  const BattlePickup({
    required this.id,
    required this.position,
    required this.radius,
    this.rarity = Rarity.common,
    this.velocity = Vec2.zero,
    this.bonus = BonusKind.unknown,
    this.weapon = WeaponPattern.unknown,
    this.role = WeaponRole.unknown,
    this.weaponType = WeaponType.shooting,
    this.swordSkin = SwordSkin.rock,
    this.count = 1,
    this.handsOnly = false,
  });

  /// Видит ли лутбокс [me]: с постоянными «мечами» — не всё.
  bool isFor(BattleParticipant? me) => !handsOnly || !(me?.hasPermanentBlades ?? false);

  bool get isWeapon => weapon != WeaponPattern.unknown || isSwords;

  bool get isSwords => weaponType == WeaponType.swords;
}

/// Снимок битвы от сервера. Клиент его не изменяет и ничего в мире не рассчитывает:
/// Колонна вразброс (TASK-150): круг, через который не пройти.
class BattleColumn {
  final Vec2 center;
  final double radius;

  const BattleColumn(this.center, this.radius);
}

/// База команды (TASK-209): круг, через который не пройти, пока он цел.
class BattleBase {
  final int team;
  final Vec2 center;
  final double radius;

  /// Прочность; 0 — разрушена.
  final int health;
  final int maxHealth;

  /// Суммарная мощь игроков команды.
  final int power;

  const BattleBase({
    required this.team,
    required this.center,
    required this.radius,
    required this.health,
    required this.maxHealth,
    this.power = 0,
  });

  bool get isBroken => health <= 0;

  /// Доля прочности, 0..1.
  double get strength => maxHealth > 0 ? (health / maxHealth).clamp(0.0, 1.0) : 0;
}

/// он только отображает снимок и отправляет намерения.
class BattleState {
  final String id;
  final BattleStatus status;
  final double mapWidth;
  final double mapHeight;
  final List<BattleParticipant> participants;
  final List<BattleProjectile> projectiles;
  final List<BattlePickup> pickups;

  /// Лучи лазеров (DODGEPOINT-38).
  final List<BattleBeam> beams;

  /// Когда снимок получен — подстраивает часы воспроизведения (BattleView).
  final DateTime receivedAt;

  /// Номер шага симуляции; 0 — снимок не с шага (ответ на команду).
  final int tick;

  /// Время мира на момент снимка, мс (сумма шагов на сервере); 0 — нет.
  final int worldTimeMs;

  /// Текущий радиус стены арены (арена сужается во время боя); 0 — неизвестен.
  final double arenaRadius;

  /// Радиус колонны в центре арены (TASK-98); 0 — колонны нет.
  final double columnRadius;

  /// Колонны вразброс (TASK-150).
  final List<BattleColumn> columns;

  /// Идёт выкладка сервиса (TASK-156): «Сервер будет скоро перезагружен».
  final bool maintenance;

  /// Длина меча первого ряда (TASK-124), ед: по ней размер мечей рядов (TASK-135).
  final double swordLength;

  /// Победитель (TASK-179): бой закончен; null — победителя нет.
  final String? championId;

  /// Базы команд (TASK-209), и разрушенные; пусто — обычный бой.
  final List<BattleBase> bases;

  /// Команда-победитель (TASK-209): бой закончен; 0 — её нет.
  final int winnerTeam;

  /// Ближний бой (TASK-262), см. BattleArena; [viewAngle] 0 — обычный бой.
  final double viewAngle;
  final double shieldGlow;
  final double hasteGlow;
  final double hasteStep;
  final double sight;

  final int meleeDamage;
  final double respawnDelay;

  /// Сколько осталось до конца боя на момент снимка, мс; 0 — бой бесконечный.
  final int remainingMs;

  /// Капканы (TASK-281).
  final List<BattleZone> zones;

  /// Кто кого убил за последние секунды (TASK-310), старые первыми.
  final List<BattleKill> kills;

  const BattleState({
    required this.id,
    required this.status,
    required this.mapWidth,
    required this.mapHeight,
    required this.participants,
    required this.projectiles,
    required this.pickups,
    required this.receivedAt,
    this.tick = 0,
    this.worldTimeMs = 0,
    this.arenaRadius = 0,
    this.columnRadius = 0,
    this.columns = const [],
    this.maintenance = false,
    this.swordLength = 100,
    this.championId,
    this.bases = const [],
    this.winnerTeam = 0,
    this.viewAngle = 0,
    this.shieldGlow = 1,
    this.hasteGlow = 1,
    this.hasteStep = 0,
    this.sight = 0,
    this.meleeDamage = 0,
    this.respawnDelay = 0,
    this.remainingMs = 0,
    this.zones = const [],
    this.kills = const [],
    this.beams = const [],
  });

  /// Радиус круга, вписанного в карту, — стена в начале боя; 0 — карты нет.
  double get fullArenaRadius => math.min(mapWidth, mapHeight) / 2;

  /// Где сейчас стена: текущий радиус с сервера, без него — полный круг карты.
  double get wallRadius {
    final full = fullArenaRadius;
    return arenaRadius > 0 && arenaRadius < full ? arenaRadius : full;
  }

  /// Бой с базами (TASK-209).
  bool get hasBases => bases.isNotEmpty;

  BattleBase? baseOf(int team) {
    for (final base in bases) {
      if (base.team == team) return base;
    }
    return null;
  }

  bool get isMelee => viewAngle > 0;

  /// Конус обзора бойца, градусы: с лутбоксом «угол обзора» шире (TASK-281).
  double viewAngleOf(BattleParticipant p) => math.max(viewAngle, p.effect(BonusKind.view)?.strength ?? 0);

  /// Радиус круга, в котором боец видит и за спиной (TASK-307), ед; «чутьё» (TASK-281) его расширяет.
  double nearOf(BattleParticipant p) => math.max(sight * p.radius, p.effect(BonusKind.sense)?.strength ?? 0);

  /// Сколько «скоростей» собрал боец (TASK-297).
  int hastesOf(BattleParticipant p) => hasteStep > 0 ? math.max(0, ((p.haste - 1) / hasteStep).round()) : 0;

  /// Наступил на ловушку-вспышку (TASK-290): виден всем и отовсюду.
  static bool isRevealed(BattleParticipant p) => p.effect(BonusKind.reveal) != null;

  /// Невидим ли [p] для [viewer]; свои видят своих.
  static bool hides(BattleParticipant p, BattleParticipant viewer) =>
      p.effect(BonusKind.invisibility) != null && !viewer.isFriend(p) && !isRevealed(p);

  /// Выбыл в ближнем бою и ждёт возвращения.
  bool isDown(BattleParticipant p) => isMelee && p.isActive && p.lives <= 0;

  /// Место круга радиуса [radius], не заходящее за стену и в колонны (TASK-271): между снимками он нарисовал бы себя в них.
  Vec2 outOfWalls(Vec2 position, double radius) {
    final center = Vec2(mapWidth / 2, mapHeight / 2);
    var result = position;

    void push(Vec2 from, double keep) {
      final away = result - from;
      final distance = away.length;
      if (distance < keep && distance > 1e-9) result = from + away * (keep / distance);
    }

    if (columnRadius > 0) push(center, columnRadius + radius);
    for (final c in columns) {
      push(c.center, c.radius + radius);
    }
    final out = result - center;
    final limit = math.max(0.0, wallRadius - radius);
    return out.length > limit && wallRadius > 0 ? center + out * (limit / out.length) : result;
  }

  bool get isStarted => status == BattleStatus.started;

  bool get isTerminal =>
      status == BattleStatus.finished || status == BattleStatus.cancelled || status == BattleStatus.timeout;

  BattleParticipant? participant(String profileId) {
    for (final p in participants) {
      if (p.profileId == profileId) return p;
    }
    return null;
  }

  int get activeCount => participants.where((p) => p.isActive).length;
}
