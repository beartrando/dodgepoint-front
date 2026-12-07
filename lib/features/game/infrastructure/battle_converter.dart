import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';

/// proto ↔ клиентская модель битвы.
class BattleConverter {
  const BattleConverter._();

  static const _timestamp = TimestampConverter();

  /// Снимок арены. Карты в снимке нет — она берётся из свойств битвы.
  static BattleState fromProto(battle_proto.BattleObject battle, {BattleProperties? properties, DateTime? receivedAt}) {
    final received = receivedAt ?? DateTime.now();

    return BattleState(
      id: battle.id,
      status: _status(battle.status),
      mapWidth: properties?.mapWidth ?? 0,
      mapHeight: properties?.mapHeight ?? 0,
      participants: [
        for (final p in battle.participants)
          BattleParticipant(
            profileId: p.profileId,
            state: _participantState(p.state),
            connected: p.connected,
            position: _vec(p.position),
            velocity: _vec(p.velocity),
            radius: p.radius,
            lives: p.lives,
            invulnerableUntil: p.hasInvulnerableUntil() ? _timestamp.from(p.invulnerableUntil) : null,
            targetId: p.targetId.isEmpty ? null : p.targetId,
            aim: _vec(p.aim),
            lastIntentSeq: p.lastIntentSeq,
          ),
      ],
      projectiles: [
        for (final p in battle.projectiles)
          BattleProjectile(
            id: p.id,
            ownerId: p.ownerId,
            position: _vec(p.position),
            velocity: _vec(p.velocity),
            radius: p.radius,
          ),
      ],
      pickups: [for (final p in battle.pickups) BattlePickup(id: p.id, position: _vec(p.position), radius: p.radius)],
      receivedAt: received,
      tick: battle.tick,
      worldTimeMs: battle.worldTimeMs,
      arenaRadius: battle.arenaRadius,
    );
  }

  static BattleProperties propertiesFromProto(battle_proto.BattleProperties properties) {
    return BattleProperties(
      id: properties.id,
      status: _status(properties.status),
      playerIds: List.unmodifiable(properties.playerIds),
      botIds: List.unmodifiable(properties.botIds),
      mapWidth: properties.hasMap() ? properties.map.width : 0,
      mapHeight: properties.hasMap() ? properties.map.height : 0,
      rating: List.unmodifiable(
        properties.rating.map(
          (row) => BattleRatingRow(
            profileId: row.profileId,
            hitsDealt: row.hitsDealt,
            hitsTaken: row.hitsTaken,
            eliminations: row.eliminations,
          ),
        ),
      ),
    );
  }

  static battle_proto.BattleIntent intentToProto(BattleIntent intent) {
    return battle_proto.BattleIntent()
      ..move = (battle_proto.Vec2()
        ..x = intent.move.x
        ..y = intent.move.y)
      ..aim = (battle_proto.Vec2()
        ..x = intent.aimX
        ..y = 0)
      ..switchTarget = switch (intent.switchTarget) {
        TargetSwitch.next => battle_proto.TargetSwitch.TARGET_SWITCH_NEXT,
        TargetSwitch.nearest => battle_proto.TargetSwitch.TARGET_SWITCH_NEAREST,
        TargetSwitch.none => battle_proto.TargetSwitch.TARGET_SWITCH_NONE,
      }
      ..fire = intent.fire;
  }

  static Vec2 _vec(battle_proto.Vec2 v) => Vec2(v.x, v.y);

  static BattleStatus _status(battle_proto.BattleStatus status) => switch (status) {
    battle_proto.BattleStatus.CREATED => BattleStatus.created,
    battle_proto.BattleStatus.MATCHED => BattleStatus.matched,
    battle_proto.BattleStatus.READY => BattleStatus.ready,
    battle_proto.BattleStatus.STARTED => BattleStatus.started,
    battle_proto.BattleStatus.FINISHED => BattleStatus.finished,
    battle_proto.BattleStatus.CANCELLED => BattleStatus.cancelled,
    battle_proto.BattleStatus.TIMEOUT => BattleStatus.timeout,
    _ => BattleStatus.unknown,
  };

  static ParticipantState _participantState(battle_proto.ParticipantState state) => switch (state) {
    battle_proto.ParticipantState.PARTICIPANT_ACTIVE => ParticipantState.active,
    battle_proto.ParticipantState.PARTICIPANT_ELIMINATED => ParticipantState.eliminated,
    battle_proto.ParticipantState.PARTICIPANT_LEFT => ParticipantState.left,
    _ => ParticipantState.unknown,
  };
}
