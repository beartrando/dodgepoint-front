import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

battle_proto.Vec2 _v(double x, double y) => battle_proto.Vec2()
  ..x = x
  ..y = y;

void main() {
  group('BattleConverter', () {
    test('properties carry the map; queued and formed battles', () {
      final properties = BattleConverter.propertiesFromProto(
        battle_proto.BattleProperties()
          ..id = 'b1'
          ..status = battle_proto.BattleStatus.MATCHED
          ..playerIds.addAll(['me', 'enemy'])
          ..map = (battle_proto.BattleMap()
            ..width = 2000
            ..height = 1500),
      );

      expect(properties.hasMap, isTrue);
      expect(properties.isFormed, isTrue);
      expect(properties.isQueued, isFalse);
      expect(properties.playerIds, ['me', 'enemy']);

      final queued = BattleConverter.propertiesFromProto(
        battle_proto.BattleProperties()
          ..id = 'b2'
          ..status = battle_proto.BattleStatus.CREATED,
      );

      expect(queued.isQueued, isTrue);
      expect(queued.hasMap, isFalse);
    });

    test('parses the gateway JSON of BattlePropertiesResponse', () {
      final properties = BattleClient.parseProperties(
        '{"properties":{"id":"b1","status":4,"playerIds":["me"],"botIds":[],'
        '"map":{"width":2000,"height":2000},"createdAt":"2026-12-03T10:00:00.000Z"}}',
      )!;

      expect(properties.id, 'b1');
      expect(properties.status, BattleStatus.started);
      expect(properties.mapWidth, 2000);
      expect(BattleClient.parseProperties('{}'), isNull);
    });

    test('maps a server snapshot to the client model', () {
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..connected = true
            ..position = _v(10, 20)
            ..velocity = _v(1, 0)
            ..radius = 18
            ..lives = 4
            ..targetId = 'enemy'
            ..invulnerableUntil = (Timestamp()..seconds = Int64(2000000000)),
        )
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'enemy'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ELIMINATED,
        )
        ..projectiles.add(
          battle_proto.BattleProjectile()
            ..id = 'p1'
            ..ownerId = 'me'
            ..position = _v(5, 5)
            ..velocity = _v(0, -620)
            ..radius = 5,
        );

      final state = BattleConverter.fromProto(
        proto,
        properties: const BattleProperties(
          id: 'b1',
          status: BattleStatus.started,
          playerIds: ['me', 'enemy'],
          mapWidth: 2000,
          mapHeight: 1500,
        ),
      );

      expect(state.status, BattleStatus.started);
      expect(state.mapWidth, 2000);
      expect(state.mapHeight, 1500);
      expect(state.activeCount, 1);

      final me = state.participant('me')!;
      expect(me.position, const Vec2(10, 20));
      expect(me.lives, 4);

      // TASK-146: дробные жизни — из lives_exact, если engine их прислал.
      proto.participants.first.livesExact = 3.5;
      expect(BattleConverter.fromProto(proto).participant('me')!.lives, 3.5);

      // TASK-149, 150: сдвиг обзора участника и колонны вразброс.
      proto.participants.first.look = _v(120, -80);
      proto.columns.add(battle_proto.BattleColumn()
        ..center = _v(300, 400)
        ..radius = 90);
      final next = BattleConverter.fromProto(proto);
      expect(next.participant('me')!.look, const Vec2(120, -80));
      expect(next.columns.single.center, const Vec2(300, 400));
      expect(next.columns.single.radius, 90);
      final intent = BattleConverter.intentToProto(const BattleIntent(look: Vec2(30, 40)));
      expect([intent.look.x, intent.look.y], [30, 40]);
      expect(const BattleIntent(look: Vec2(30, 40)).isIdle, isFalse);
      expect(const BattleIntent(look: Vec2(0.1, 0)).isIdle, isTrue);
      expect(me.targetId, 'enemy');
      expect(me.invulnerableUntil, isNotNull);

      expect(state.participant('enemy')!.state, ParticipantState.eliminated);
      expect(state.participant('enemy')!.targetId, isNull);
      expect(state.projectiles.single.velocity, const Vec2(0, -620));
    });

    test('TASK-61: устаревшие Ring, «Энергия» и второстепенная роль — unknown', () {
      final state = BattleConverter.fromProto(battle_proto.BattleObject()
        ..id = 'b1'
        ..participants.add(battle_proto.BattleParticipant()
          ..profileId = 'me'
          ..primary = (battle_proto.BattleWeapon()..pattern = battle_proto.WeaponPattern.PATTERN_RING))
        ..pickups.addAll([
          battle_proto.BattlePickup()
            ..id = 'w'
            ..weapon = battle_proto.WeaponPattern.PATTERN_LASER
            ..role = battle_proto.WeaponRole.WEAPON_SECONDARY,
          battle_proto.BattlePickup()
            ..id = 'c'
            ..bonus = battle_proto.BonusKind.BONUS_CHARGE,
        ]));

      expect(state.participant('me')!.primary!.pattern, WeaponPattern.unknown);
      expect(state.pickups[0].role, WeaponRole.unknown);
      expect(state.pickups[1].bonus, BonusKind.unknown);
    });

    test('намерение → proto: движение и направление стрельбы правым стиком (TASK-57)', () {
      final proto = BattleConverter.intentToProto(const BattleIntent(move: Vec2(0.6, -0.8), aim: Vec2(-0.5, 0.7)));

      expect(proto.move.x, closeTo(0.6, 1e-9));
      expect(proto.move.y, closeTo(-0.8, 1e-9));
      expect(proto.fireDirection.x, closeTo(-0.5, 1e-9));
      expect(proto.fireDirection.y, closeTo(0.7, 1e-9));
      expect(proto.hasAim(), isFalse);
    });

    test('снимок: направление стрельбы участника (TASK-57); нет поля — ноль', () {
      final state = BattleConverter.fromProto(battle_proto.BattleObject()
        ..id = 'b1'
        ..participants.addAll([
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..fireDirection = (battle_proto.Vec2()..x = -1),
          battle_proto.BattleParticipant()..profileId = 'other',
        ]));

      expect(state.participant('me')!.fireDirection, const Vec2(-1, 0));
      expect(state.participant('other')!.fireDirection, Vec2.zero);
    });

    test('снимок: действующие бонусы, лутбоксы с редкостью (DODGEPOINT-37); способности игнорируются (TASK-61)', () {
      final until = DateTime.utc(2026, 1, 1, 0, 0, 10);
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..abilities.addAll([
              battle_proto.BattleAbility()
                ..slot = battle_proto.AbilitySlot.ABILITY_SLOT_UP
                ..kind = battle_proto.AbilityKind.ABILITY_WEAPON
                ..charge = 0.75,
              battle_proto.BattleAbility()
                ..slot = battle_proto.AbilitySlot.ABILITY_SLOT_DOWN
                ..kind = battle_proto.AbilityKind.ABILITY_WEAPON
                ..charge = 0.25,
            ])
            ..effects.add(
              battle_proto.BattleEffect()
                ..kind = battle_proto.BonusKind.BONUS_SHIELD
                ..rarity = battle_proto.Rarity.RARITY_EPIC
                ..until = Timestamp.fromDateTime(until)
                ..charges = 2,
            ),
        )
        ..pickups.add(
          battle_proto.BattlePickup()
            ..id = 'p1'
            ..kind = battle_proto.PickupKind.PICKUP_LOOTBOX
            ..rarity = battle_proto.Rarity.RARITY_RARE
            ..radius = 14
            ..position = (battle_proto.Vec2()..x = 5)
            ..velocity = (battle_proto.Vec2()..x = -10),
        );

      final state = BattleConverter.fromProto(proto);
      final me = state.participant('me')!;

      expect(me.effect(BonusKind.shield)!.rarity, Rarity.epic);
      expect(me.effect(BonusKind.shield)!.charges, 2);
      expect(me.effect(BonusKind.shield)!.until.isAtSameMomentAs(until), isTrue);
      expect(state.pickups.single.rarity, Rarity.rare);
      expect(state.pickups.single.velocity, const Vec2(-10, 0));
    });

    test('DODGEPOINT-38: оружие участника, паттерн снаряда, лучи, содержимое лутбоксов, тап «взять»', () {
      final until = DateTime.utc(2026, 1, 1, 0, 0, 1);
      battle_proto.BattleWeapon weapon(battle_proto.WeaponPattern pattern, battle_proto.Rarity rarity) =>
          battle_proto.BattleWeapon()
            ..pattern = pattern
            ..rarity = rarity;
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..primary = weapon(battle_proto.WeaponPattern.PATTERN_SPIRAL, battle_proto.Rarity.RARITY_EPIC),
        )
        ..projectiles.add(
          battle_proto.BattleProjectile()
            ..id = 'p1'
            ..pattern = battle_proto.WeaponPattern.PATTERN_ROCKET_SALVO,
        )
        ..beams.add(
          battle_proto.BattleBeam()
            ..id = 'l1'
            ..ownerId = 'me'
            ..from = (battle_proto.Vec2()..x = 1)
            ..to = (battle_proto.Vec2()..y = -400)
            ..width = 6
            ..until = Timestamp.fromDateTime(until),
        )
        ..pickups.addAll([
          battle_proto.BattlePickup()
            ..id = 'w'
            ..weapon = battle_proto.WeaponPattern.PATTERN_DOUBLE
            ..role = battle_proto.WeaponRole.WEAPON_PRIMARY,
          battle_proto.BattlePickup()
            ..id = 'b'
            ..bonus = battle_proto.BonusKind.BONUS_MAGNET,
        ]);

      final state = BattleConverter.fromProto(proto);
      final me = state.participant('me')!;

      expect([me.primary!.pattern, me.primary!.rarity], [WeaponPattern.spiral, Rarity.epic]);
      expect(state.projectiles.single.pattern, WeaponPattern.rocketSalvo);
      expect(state.beams.single.to, const Vec2(0, -400));
      expect(state.beams.single.until.isAtSameMomentAs(until), isTrue);
      expect([state.pickups[0].isWeapon, state.pickups[0].weapon, state.pickups[0].role], [true, WeaponPattern.doubleShot, WeaponRole.primary]);
      expect([state.pickups[1].isWeapon, state.pickups[1].bonus], [false, BonusKind.magnet]);

      // DODGEPOINT-39: лутбоксы арены
      BonusKind bonus(battle_proto.BonusKind kind) =>
          BattleConverter.fromProto(battle_proto.BattleObject()
                ..id = 'b'
                ..pickups.add(battle_proto.BattlePickup()
                  ..id = 'a'
                  ..bonus = kind))
              .pickups
              .single
              .bonus;
      // Лутбоксов арены нет (TASK-145).
      expect(bonus(battle_proto.BonusKind.BONUS_ARENA_GROW), BonusKind.unknown);

      expect(BattleConverter.intentToProto(const BattleIntent(pick: true)).pick, isTrue);
      expect(BattleConverter.intentToProto(const BattleIntent(move: Vec2(1, 0))).pick, isFalse);
    });

    test('снимок: номер подтверждённого пакета участника, номер шага и время мира', () {
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..tick = 42
        ..worldTimeMs = 2105
        ..participants.add(
          battle_proto.BattleParticipant()
            ..profileId = 'me'
            ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..lastIntentSeq = 17,
        );

      final state = BattleConverter.fromProto(proto);

      expect(state.tick, 42);
      expect(state.worldTimeMs, 2105);
      expect(state.participant('me')!.lastIntentSeq, 17);
    });

    test('снимок старого engine без новых полей — нули', () {
      final state = BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..id = 'b1'
          ..participants.add(battle_proto.BattleParticipant()..profileId = 'me'),
      );

      expect(state.tick, 0);
      expect(state.worldTimeMs, 0);
      expect(state.participant('me')!.lastIntentSeq, 0);
      expect(state.arenaRadius, 0);
      expect(state.maintenance, isFalse);
    });

    test('снимок: идёт выкладка сервиса (TASK-156)', () {
      final state = BattleConverter.fromProto(battle_proto.BattleObject()
        ..id = 'b1'
        ..maintenance = true);

      expect(state.maintenance, isTrue);
    });

    test('сужение арены (DODGEPOINT-34): стена на текущем радиусе из снимка', () {
      final properties = BattleProperties(
        id: 'b1',
        status: BattleStatus.started,
        playerIds: const ['me'],
        mapWidth: 2000,
        mapHeight: 1500,
      );
      BattleState snapshot(double radius) => BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..id = 'b1'
          ..arenaRadius = radius,
        properties: properties,
      );

      expect(snapshot(400).arenaRadius, 400);
      expect(snapshot(400).fullArenaRadius, 750);
      expect(snapshot(400).wallRadius, 400);
      // Старый engine (0) или радиус больше карты — полный круг.
      expect(snapshot(0).wallRadius, 750);
      expect(snapshot(5000).wallRadius, 750);
    });
  });
}
