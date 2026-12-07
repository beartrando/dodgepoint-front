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
      expect(me.targetId, 'enemy');
      expect(me.invulnerableUntil, isNotNull);

      expect(state.participant('enemy')!.state, ParticipantState.eliminated);
      expect(state.participant('enemy')!.targetId, isNull);
      expect(state.projectiles.single.velocity, const Vec2(0, -620));
    });

    test('намерение → proto: движение и правый стик (DODGEPOINT-37)', () {
      final proto = BattleConverter.intentToProto(const BattleIntent(move: Vec2(0.6, -0.8), aim: Vec2(-0.5, 0.7)));

      expect(proto.move.x, closeTo(0.6, 1e-9));
      expect(proto.move.y, closeTo(-0.8, 1e-9));
      expect(proto.aim.x, closeTo(-0.5, 1e-9));
      expect(proto.aim.y, closeTo(0.7, 1e-9));
    });

    test('снимок: шкалы способностей, действующие бонусы, лутбоксы с редкостью (DODGEPOINT-37)', () {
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
                ..kind = battle_proto.AbilityKind.ABILITY_SHOT
                ..charge = 0.75,
              battle_proto.BattleAbility()
                ..slot = battle_proto.AbilitySlot.ABILITY_SLOT_DOWN
                ..kind = battle_proto.AbilityKind.ABILITY_VOLLEY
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

      expect(me.ability(AbilitySlot.up)!.kind, AbilityKind.shot);
      expect(me.ability(AbilitySlot.up)!.charge, closeTo(0.75, 1e-6));
      expect(me.ability(AbilitySlot.down)!.kind, AbilityKind.volley);
      expect(me.effect(BonusKind.shield)!.rarity, Rarity.epic);
      expect(me.effect(BonusKind.shield)!.charges, 2);
      expect(me.effect(BonusKind.shield)!.until.isAtSameMomentAs(until), isTrue);
      expect(state.pickups.single.rarity, Rarity.rare);
      expect(state.pickups.single.velocity, const Vec2(-10, 0));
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
