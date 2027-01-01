import 'dart:math' as math;

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/infrastructure/known_fighters.dart';
import 'package:front/features/game/infrastructure/projectile_flight.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';

/// proto ↔ клиентская модель битвы.
class BattleConverter {
  const BattleConverter._();

  static const _timestamp = TimestampConverter();

  /// Снимок арены. Карты, колонн, места баз и длины мечей в снимке нет — они из свойств битвы.
  /// [pickups] — все бонусы, если в снимке только их изменения (KnownPickups);
  /// [projectiles] — так же все снаряды (KnownProjectiles).
  static BattleState fromProto(
    battle_proto.BattleObject battle, {
    BattleProperties? properties,
    DateTime? receivedAt,
    List<BattlePickup>? pickups,
    List<BattleProjectile>? projectiles,
  }) {
    final received = receivedAt ?? DateTime.now();
    final arena = properties?.arena ?? const BattleArena();
    final places = {for (final base in arena.bases) base.team: base};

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
            // Дробные жизни (TASK-146); старый engine шлёт только целые.
            lives: p.livesExact > 0 ? p.livesExact : p.lives.toDouble(),
            invulnerableUntil: p.hasInvulnerableUntil() ? _timestamp.from(p.invulnerableUntil) : null,
            targetId: p.targetId.isEmpty ? null : p.targetId,
            aim: _vec(p.aim),
            lastIntentSeq: p.lastIntentSeq,
            effects: [
              for (final e in p.effects)
                BattleEffect(
                  kind: _bonus(e.kind),
                  rarity: _rarity(e.rarity),
                  until: _timestamp.from(e.until),
                  charges: e.charges,
                  strength: e.strength,
                ),
            ],
            primary: p.hasPrimary() ? _weapon(p.primary) : null,
            power: p.power,
            swords: [
              for (final r in p.swordRows)
                BattleSwordRow(
                  count: r.count,
                  capacity: r.capacity,
                  phase: r.phase,
                  spin: r.spin,
                  hilt: r.hilt,
                  length: r.length,
                  wounded: r.wounded,
                  angles: r.velocities.length == r.angles.length ? List.of(r.angles) : const [],
                  velocities: r.velocities.length == r.angles.length ? List.of(r.velocities) : const [],
                ),
            ],
            swordRadius: p.swordRadius,
            swordReach: p.swordReach,
            skin: _skin(p.skin),
            canUpgrade: p.canUpgrade,
            victoryProgress: p.victoryProgress,
            team: p.team,
            respawns: p.respawns,
            fireRange: p.fireRange,
            armorAngle: p.armorAngle,
            armorArc: p.armorArc,
            armorRadius: p.armorRadius,
            strikes: p.strikes,
            haste: p.haste > 0 ? p.haste / 100 : 1,
          ),
      ],
      projectiles: projectiles ?? battle.projectiles.map(projectileFromProto).toList(),
      beams: [
        for (final b in battle.beams)
          BattleBeam(
            id: b.id,
            ownerId: b.ownerId,
            from: _vec(b.from),
            to: _vec(b.to),
            width: b.width,
            until: _timestamp.from(b.until),
            damage: math.max(1, b.damage),
          ),
      ],
      pickups: pickups ?? [for (final p in battle.pickups) pickupFromProto(p)],
      receivedAt: received,
      tick: battle.tick,
      worldTimeMs: battle.worldTimeMs,
      arenaRadius: arena.radius,
      columnRadius: arena.columnRadius,
      columns: arena.columns,
      maintenance: battle.maintenance,
      swordLength: arena.swordLength > 0 ? arena.swordLength : 100,
      championId: battle.championId.isEmpty ? null : battle.championId,
      bases: [
        for (final b in battle.bases)
          BattleBase(
            team: b.team,
            center: places[b.team]?.center ?? Vec2.zero,
            radius: places[b.team]?.radius ?? 0,
            health: b.health,
            maxHealth: places[b.team]?.maxHealth ?? 0,
            power: b.power,
          ),
      ],
      winnerTeam: battle.winnerTeam,
      viewAngle: arena.viewAngle,
      shieldGlow: arena.shieldGlow,
      hasteGlow: arena.hasteGlow,
      hasteStep: arena.hasteStep,
      sight: arena.sight,
      meleeDamage: arena.meleeDamage,
      respawnDelay: arena.respawnDelay,
      remainingMs: battle.remainingMs,
      zones: [
        for (final z in battle.zones)
          BattleZone(kind: _bonus(z.kind), ownerId: z.ownerId, center: _vec(z.center), radius: z.radius, until: _timestamp.from(z.until)),
      ],
      kills: [
        for (final k in battle.kills) BattleKill(id: k.id, killerId: k.killerId, victimId: k.victimId, weapon: _killWeapon(k.weapon)),
      ],
    );
  }

  static BattlePickup pickupFromProto(battle_proto.BattlePickup p) => BattlePickup(
    id: p.id,
    position: _vec(p.position),
    radius: p.radius,
    rarity: _rarity(p.rarity),
    velocity: _vec(p.velocity),
    bonus: _bonus(p.bonus),
    weapon: _pattern(p.weapon),
    role: _role(p.role),
    weaponType: _type(p.weaponType),
    swordSkin: _skin(p.swordSkin),
    count: p.count > 1 ? p.count : 1,
    handsOnly: p.handsOnly,
  );

  static BattleProperties propertiesFromProto(battle_proto.BattleProperties properties) {
    return BattleProperties(
      id: properties.id,
      status: _status(properties.status),
      playerIds: List.unmodifiable(properties.playerIds),
      botIds: List.unmodifiable(properties.botIds),
      mapWidth: properties.hasMap() ? properties.map.width : 0,
      mapHeight: properties.hasMap() ? properties.map.height : 0,
      arena: _arena(properties.map),
      musicTracks: List.unmodifiable(properties.musicTracks),
    );
  }

  static BattleArena _arena(battle_proto.BattleMap map) => BattleArena(
    radius: map.radius,
    columnRadius: map.columnRadius,
    columns: List.unmodifiable([for (final c in map.columns) BattleColumn(_vec(c.center), c.radius)]),
    bases: List.unmodifiable([
      for (final b in map.bases)
        BattleBase(team: b.team, center: _vec(b.center), radius: b.radius, health: 0, maxHealth: b.maxHealth, power: 0),
    ]),
    swordLength: map.swordLength,
    swordRadius: map.swordRadius,
    swordRows: List.unmodifiable(map.swordRows.map(KnownFighters.shapeFromProto)),
    viewAngle: map.viewAngle,
    shieldGlow: map.shieldGlow > 0 ? map.shieldGlow : 1,
    hasteGlow: map.hasteGlow > 0 ? map.hasteGlow : 1,
    hasteStep: map.hasteStep,
    sight: map.sight,
    meleeDamage: map.meleeDamage,
    respawnDelay: map.respawnDelay,
    version: map.version,
  );

  static BattleRating ratingFromProto(battle_proto.BattleRating rating) => BattleRating(
    List.unmodifiable([
      for (final row in rating.rows)
        BattleRatingRow(
          profileId: row.profileId,
          items: row.items,
          blades: row.blades,
          hitsDealt: row.hitsDealt,
          hitsTaken: row.hitsTaken,
          eliminations: row.eliminations,
        ),
    ]),
    isFinal: rating.final_2,
  );

  static battle_proto.BattleIntent intentToProto(BattleIntent intent) {
    return battle_proto.BattleIntent()
      ..move = (battle_proto.Vec2()
        ..x = intent.move.x
        ..y = intent.move.y)
      ..armorDirection = (battle_proto.Vec2()
        ..x = intent.armor.x
        ..y = intent.armor.y)
      ..pick = intent.pick
      ..upgrade = intent.upgrade;
  }

  static KillWeapon _killWeapon(battle_proto.KillWeapon weapon) => switch (weapon) {
    battle_proto.KillWeapon.KILL_WEAPON_SWORDS => KillWeapon.swords,
    battle_proto.KillWeapon.KILL_WEAPON_KNIFE => KillWeapon.knife,
    _ => KillWeapon.gun,
  };

  static BattleWeapon _weapon(battle_proto.BattleWeapon w) =>
      BattleWeapon(_pattern(w.pattern), _rarity(w.rarity), _type(w.type));

  static WeaponType _type(battle_proto.WeaponType type) =>
      type == battle_proto.WeaponType.WEAPON_TYPE_SWORDS ? WeaponType.swords : WeaponType.shooting;

  static WeaponPattern _pattern(battle_proto.WeaponPattern pattern) => switch (pattern) {
    battle_proto.WeaponPattern.PATTERN_SINGLE => WeaponPattern.single,
    battle_proto.WeaponPattern.PATTERN_LASER => WeaponPattern.laser,
    battle_proto.WeaponPattern.PATTERN_SPIRAL => WeaponPattern.spiral,
    battle_proto.WeaponPattern.PATTERN_WAVE => WeaponPattern.wave,
    _ => WeaponPattern.unknown,
  };

  static WeaponRole _role(battle_proto.WeaponRole role) => switch (role) {
    battle_proto.WeaponRole.WEAPON_PRIMARY => WeaponRole.primary,
    _ => WeaponRole.unknown,
  };

  static BonusKind _bonus(battle_proto.BonusKind kind) => switch (kind) {
    battle_proto.BonusKind.BONUS_HEART => BonusKind.heart,
    battle_proto.BonusKind.BONUS_SPEED => BonusKind.speed,
    battle_proto.BonusKind.BONUS_FIRE_RATE => BonusKind.fireRate,
    battle_proto.BonusKind.BONUS_SHIELD => BonusKind.shield,
    battle_proto.BonusKind.BONUS_MULTISHOT => BonusKind.multishot,
    battle_proto.BonusKind.BONUS_BLAST => BonusKind.blast,
    battle_proto.BonusKind.BONUS_MAGNET => BonusKind.magnet,
    battle_proto.BonusKind.BONUS_WEAPON_BOOST => BonusKind.weaponBoost,
    battle_proto.BonusKind.BONUS_SWORD => BonusKind.sword,
    battle_proto.BonusKind.BONUS_VIEW => BonusKind.view,
    battle_proto.BonusKind.BONUS_INVISIBILITY => BonusKind.invisibility,
    battle_proto.BonusKind.BONUS_DASH => BonusKind.dash,
    battle_proto.BonusKind.BONUS_SENSE => BonusKind.sense,
    battle_proto.BonusKind.BONUS_TRAP => BonusKind.trap,
    battle_proto.BonusKind.BONUS_HASTE => BonusKind.haste,
    battle_proto.BonusKind.BONUS_REVEAL => BonusKind.reveal,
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

  /// [flight] — где снаряд сейчас, если прислан он раньше (TASK-126).
  static BattleProjectile projectileFromProto(battle_proto.BattleProjectile p, {ProjectileFlight? flight}) =>
      BattleProjectile(
        id: p.id,
        ownerId: p.ownerId,
        position: flight?.position ?? _vec(p.position),
        velocity: flight?.velocity ?? _vec(p.velocity),
        radius: p.radius,
        pattern: _pattern(p.pattern),
        damage: p.damage == 0 ? 1 : p.damage,
      );

  /// Вид мечей (TASK-141); скины до него — камень.
  static SwordSkin _skin(battle_proto.SwordSkin skin) => switch (skin) {
    battle_proto.SwordSkin.SWORD_SKIN_SCISSORS => SwordSkin.scissors,
    battle_proto.SwordSkin.SWORD_SKIN_PAPER => SwordSkin.paper,
    battle_proto.SwordSkin.SWORD_SKIN_BLADE => SwordSkin.blade,
    _ => SwordSkin.rock,
  };
}
