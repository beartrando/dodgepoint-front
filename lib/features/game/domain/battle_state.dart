import 'package:front/features/game/domain/vec2.dart';

/// Стадия битвы. Битва стартует, когда набралось достаточно участников,
/// и дальше идёт, пока в ней есть активные участники.
enum BattleStatus { unknown, created, matched, ready, started, finished, cancelled, timeout }

/// Состояние участника.
enum ParticipantState { unknown, active, eliminated, left }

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
  });

  bool get isActive => state == ParticipantState.active;

  bool isInvulnerable(DateTime now) =>
      invulnerableUntil != null && now.isBefore(invulnerableUntil!);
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

/// Бонус на карте (пока только +1 жизнь).
class BattlePickup {
  final String id;
  final Vec2 position;
  final double radius;

  const BattlePickup({required this.id, required this.position, required this.radius});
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

  /// Когда снимок получен — для визуальной экстраполяции между снимками.
  final DateTime receivedAt;

  const BattleState({
    required this.id,
    required this.status,
    required this.mapWidth,
    required this.mapHeight,
    required this.participants,
    required this.projectiles,
    required this.pickups,
    required this.receivedAt,
  });

  bool get isStarted => status == BattleStatus.started;

  /// Битва набирается и ждёт второго участника: только тогда показывается ожидание
  /// и подключается бот. MATCHED/READY — соперник уже есть (или игрок вошёл в идущую
  /// битву), снимок STARTED от engine вот-вот придёт.
  bool get isWaitingForRival => status == BattleStatus.created;

  bool get isTerminal =>
      status == BattleStatus.finished ||
      status == BattleStatus.cancelled ||
      status == BattleStatus.timeout;

  BattleParticipant? participant(String profileId) {
    for (final p in participants) {
      if (p.profileId == profileId) return p;
    }
    return null;
  }

  int get activeCount => participants.where((p) => p.isActive).length;
}
