import 'dart:math' as math;

import 'package:front/features/game/domain/vec2.dart';

/// Стадия битвы. Битва стартует, когда набралось достаточно участников,
/// и дальше идёт, пока в ней есть активные участники.
enum BattleStatus { unknown, created, matched, ready, started, finished, cancelled, timeout }

/// Состояние участника.
enum ParticipantState { unknown, active, eliminated, left }

/// Паттерн стрельбы оружия (DODGEPOINT-38).
enum WeaponPattern { unknown, single, spread, triple, laser, rocketSalvo, doubleShot, cross, spiral, wave }

/// Роль оружия: основное — автоогонь. Второстепенного нет (TASK-61).
enum WeaponRole { unknown, primary }

/// Бонус из лутбокса.
/// arenaGrow / arenaShrink (DODGEPOINT-39) — стена арены шире / уже, сразу для всех.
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
  arenaGrow,
  arenaShrink,
  weaponBoost,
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

/// Вид мечей (TASK-125): на бой не влияет.
enum SwordSkin { sword, saw, dagger, cat }

/// Секция мечей мечника (TASK-89): угол на орбите, мечей в секции и из них раненых.
/// Центр — позиция владельца + (cos angle, sin angle) · [BattleParticipant.swordOrbit].
class BattleSwordSection {
  final double angle;
  final int count;
  final int wounded;

  /// Отскочил от стены и крутится в обратную сторону (TASK-131).
  final bool reversed;

  /// Дуга мечей секции у стены, рад, серединой в [angle]; 0 — стены рядом нет (TASK-131).
  final double arc;

  const BattleSwordSection({
    required this.angle,
    required this.count,
    this.wounded = 0,
    this.reversed = false,
    this.arc = 0,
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

  const BattleEffect({required this.kind, required this.rarity, required this.until, this.charges = 0});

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
  final int lives;
  final DateTime? invulnerableUntil;
  final String? targetId;
  final Vec2 aim;

  /// Направление стрельбы правым стиком (TASK-57), координаты арены; ноль — автоприцел.
  final Vec2 fireDirection;

  /// Номер последнего принятого сервером управляющего пакета этого участника
  /// (BattleMove.seq); 0 — не было. Для своего участника — подтверждение сигнала остановки.
  final int lastIntentSeq;

  /// Действующие бонусы.
  final List<BattleEffect> effects;

  /// Основное оружие — автоогонь (DODGEPOINT-38).
  final BattleWeapon? primary;

  /// Сила оружия (TASK-56): стрелок — урон снаряда 1 + power, мечник — мечей 1 + power.
  final int power;

  /// Секции мечей мечника (TASK-89); у стрелка пусто.
  final List<BattleSwordSection> swords;

  /// Радиус орбиты мечей и хитбокс меча (TASK-89); у стрелка 0.
  final double swordOrbit;
  final double swordRadius;

  /// Вид мечей (TASK-125).
  final SwordSkin skin;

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
    this.fireDirection = Vec2.zero,
    this.lastIntentSeq = 0,
    this.effects = const [],
    this.primary,
    this.power = 0,
    this.swords = const [],
    this.swordOrbit = 0,
    this.swordRadius = 0,
    this.skin = SwordSkin.sword,
  });

  bool get isSwordsman => primary?.isSwords ?? false;

  /// Сила для значка оружия (он показывает 1 + сила). У мечника — по мечам на орбите:
  /// сила от их числа отстаёт, без мечей значок показывал бы 1 (TASK-131).
  int get badgePower => isSwordsman ? swords.fold(0, (sum, s) => sum + s.count) - 1 : power;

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

/// Луч лазера: отрезок from → to шириной width, горит до until.
class BattleBeam {
  final String id;
  final String ownerId;
  final Vec2 from;
  final Vec2 to;
  final double width;
  final DateTime until;

  const BattleBeam({
    required this.id,
    required this.ownerId,
    required this.from,
    required this.to,
    required this.width,
    required this.until,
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
  });

  bool get isWeapon => weapon != WeaponPattern.unknown || isSwords;

  bool get isSwords => weaponType == WeaponType.swords;
}

/// Снимок битвы от сервера. Клиент его не изменяет и ничего в мире не рассчитывает:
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

  /// Сколько секунд осталось до конца боя (TASK-121); 0 — без ограничения.
  final int timeLeft;

  /// Длина меча от рукояти до острия (TASK-124), ед; 0 — снимок старого сервера: два радиуса меча.
  final double swordLength;

  /// Скорость вращения мечей без стика, рад/с.
  final double swordSpin;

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
    this.timeLeft = 0,
    this.swordLength = 0,
    this.swordSpin = 2 * math.pi,
    this.beams = const [],
  });

  /// Радиус круга, вписанного в карту, — стена в начале боя; 0 — карты нет.
  double get fullArenaRadius => math.min(mapWidth, mapHeight) / 2;

  /// Где сейчас стена: текущий радиус с сервера, без него — полный круг карты.
  double get wallRadius {
    final full = fullArenaRadius;
    return arenaRadius > 0 && arenaRadius < full ? arenaRadius : full;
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
