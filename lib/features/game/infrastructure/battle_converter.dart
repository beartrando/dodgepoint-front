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
            abilities: [
              for (final a in p.abilities)
                if (_slot(a.slot) case final slot?)
                  BattleAbility(
                    slot: slot,
                    kind: _ability(a.kind),
                    charge: a.charge,
                    weapon: a.hasWeapon() ? _weapon(a.weapon) : null,
                  ),
            ],
            effects: [
              for (final e in p.effects)
                BattleEffect(
                  kind: _bonus(e.kind),
                  rarity: _rarity(e.rarity),
                  until: _timestamp.from(e.until),
                  charges: e.charges,
                ),
            ],
            primary: p.hasPrimary() ? _weapon(p.primary) : null,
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
            pattern: _pattern(p.pattern),
          ),
      ],
      beams: [
        for (final b in battle.beams)
          BattleBeam(
            id: b.id,
            ownerId: b.ownerId,
            from: _vec(b.from),
            to: _vec(b.to),
            width: b.width,
            until: _timestamp.from(b.until),
          ),
      ],
      pickups: [
        for (final p in battle.pickups)
          BattlePickup(
            id: p.id,
            position: _vec(p.position),
            radius: p.radius,
            rarity: _rarity(p.rarity),
            velocity: _vec(p.velocity),
            bonus: _bonus(p.bonus),
            weapon: _pattern(p.weapon),
            role: _role(p.role),
          ),
      ],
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
        ..x = intent.aim.x
        ..y = intent.aim.y)
      ..pick = intent.pick;
  }

  static BattleWeapon _weapon(battle_proto.BattleWeapon w) => BattleWeapon(_pattern(w.pattern), _rarity(w.rarity));

  static WeaponPattern _pattern(battle_proto.WeaponPattern pattern) => switch (pattern) {
    battle_proto.WeaponPattern.PATTERN_SINGLE => WeaponPattern.single,
    battle_proto.WeaponPattern.PATTERN_SPREAD => WeaponPattern.spread,
    battle_proto.WeaponPattern.PATTERN_TRIPLE => WeaponPattern.triple,
    battle_proto.WeaponPattern.PATTERN_RING => WeaponPattern.ring,
    battle_proto.WeaponPattern.PATTERN_LASER => WeaponPattern.laser,
    battle_proto.WeaponPattern.PATTERN_ROCKET_SALVO => WeaponPattern.rocketSalvo,
    battle_proto.WeaponPattern.PATTERN_DOUBLE => WeaponPattern.doubleShot,
    battle_proto.WeaponPattern.PATTERN_CROSS => WeaponPattern.cross,
    battle_proto.WeaponPattern.PATTERN_SPIRAL => WeaponPattern.spiral,
    battle_proto.WeaponPattern.PATTERN_WAVE => WeaponPattern.wave,
    _ => WeaponPattern.unknown,
  };

  static WeaponRole _role(battle_proto.WeaponRole role) => switch (role) {
    battle_proto.WeaponRole.WEAPON_PRIMARY => WeaponRole.primary,
    battle_proto.WeaponRole.WEAPON_SECONDARY => WeaponRole.secondary,
    _ => WeaponRole.unknown,
  };

  static AbilitySlot? _slot(battle_proto.AbilitySlot slot) => switch (slot) {
    battle_proto.AbilitySlot.ABILITY_SLOT_UP => AbilitySlot.up,
    battle_proto.AbilitySlot.ABILITY_SLOT_DOWN => AbilitySlot.down,
    _ => null,
  };

  static AbilityKind _ability(battle_proto.AbilityKind kind) => switch (kind) {
    battle_proto.AbilityKind.ABILITY_WEAPON => AbilityKind.weapon,
    _ => AbilityKind.unknown,
  };

  static BonusKind _bonus(battle_proto.BonusKind kind) => switch (kind) {
    battle_proto.BonusKind.BONUS_HEART => BonusKind.heart,
    battle_proto.BonusKind.BONUS_SPEED => BonusKind.speed,
    battle_proto.BonusKind.BONUS_CHARGE => BonusKind.charge,
    battle_proto.BonusKind.BONUS_FIRE_RATE => BonusKind.fireRate,
    battle_proto.BonusKind.BONUS_SHIELD => BonusKind.shield,
    battle_proto.BonusKind.BONUS_MULTISHOT => BonusKind.multishot,
    battle_proto.BonusKind.BONUS_BLAST => BonusKind.blast,
    battle_proto.BonusKind.BONUS_MAGNET => BonusKind.magnet,
    battle_proto.BonusKind.BONUS_ARENA_GROW => BonusKind.arenaGrow,
    battle_proto.BonusKind.BONUS_ARENA_SHRINK => BonusKind.arenaShrink,
    _ => BonusKind.unknown,
  };

  static Rarity _rarity(battle_proto.Rarity rarity) => switch (rarity) {
    battle_proto.Rarity.RARITY_COMMON => Rarity.common,
    battle_proto.Rarity.RARITY_RARE => Rarity.rare,
    battle_proto.Rarity.RARITY_EPIC => Rarity.epic,
    _ => Rarity.unknown,
  };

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
