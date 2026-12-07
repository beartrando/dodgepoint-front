import 'dart:math' as math;

import 'package:front/features/game/domain/vec2.dart';

/// Стадия битвы. Битва стартует, когда набралось достаточно участников,
/// и дальше идёт, пока в ней есть активные участники.
enum BattleStatus { unknown, created, matched, ready, started, finished, cancelled, timeout }

/// Состояние участника.
enum ParticipantState { unknown, active, eliminated, left }

/// Слот способности — направление правого стика, которое его заряжает (DODGEPOINT-37).
enum AbilitySlot { up, down }

/// Способность: срабатывает сама, когда шкала слота заполнилась.
enum AbilityKind { unknown, shot, volley }

/// Бонус из лутбокса.
enum BonusKind { unknown, heart, speed, charge, fireRate, shield, multishot, blast, magnet }

/// Редкость лутбокса и бонуса.
enum Rarity { unknown, common, rare, epic }

/// Способность в слоте со шкалой заряда 0..1.
class BattleAbility {
  final AbilitySlot slot;
  final AbilityKind kind;
  final double charge;

  const BattleAbility({required this.slot, required this.kind, required this.charge});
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

  /// Номер последнего принятого сервером управляющего пакета этого участника
  /// (BattleMove.seq); 0 — не было. Для своего участника — подтверждение сигнала остановки.
  final int lastIntentSeq;

  /// Способности по слотам (DODGEPOINT-37).
  final List<BattleAbility> abilities;

  /// Действующие бонусы.
  final List<BattleEffect> effects;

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
    this.abilities = const [],
    this.effects = const [],
  });

  bool get isActive => state == ParticipantState.active;

  BattleAbility? ability(AbilitySlot slot) {
    for (final a in abilities) {
      if (a.slot == slot) return a;
    }
    return null;
  }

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

  const BattleProjectile({
    required this.id,
    required this.ownerId,
    required this.position,
    required this.velocity,
    required this.radius,
  });
}

/// Лутбокс на карте (DODGEPOINT-37): видна редкость, бонус выпадает при подборе.
/// velocity — магнит тянет его к участнику.
class BattlePickup {
  final String id;
  final Vec2 position;
  final double radius;
  final Rarity rarity;
  final Vec2 velocity;

  const BattlePickup({
    required this.id,
    required this.position,
    required this.radius,
    this.rarity = Rarity.common,
    this.velocity = Vec2.zero,
  });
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

  /// Когда снимок получен — подстраивает часы воспроизведения (BattleView).
  final DateTime receivedAt;

  /// Номер шага симуляции; 0 — снимок не с шага (ответ на команду).
  final int tick;

  /// Время мира на момент снимка, мс (сумма шагов на сервере); 0 — нет.
  final int worldTimeMs;

  /// Текущий радиус стены арены (арена сужается во время боя); 0 — неизвестен.
  final double arenaRadius;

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
