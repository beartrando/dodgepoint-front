import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

battle_proto.Vec2 _v(double x, double y) => battle_proto.Vec2()
  ..x = x
  ..y = y;

void main() {
  group('BattleConverter', () {
    test('invulnerability is counted from the receive time, not the device clock', () {
      // Часы устройства отстают от серверных на час: остаток неуязвимости (5 с)
      // всё равно отсчитывается от момента получения снимка.
      final serverNow = DateTime.utc(2026, 1, 1, 12);
      final received = DateTime.utc(2026, 1, 1, 11);
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..updatedAt = Timestamp.fromDateTime(serverNow)
        ..participants.add(battle_proto.BattleParticipant()
          ..profileId = 'me'
          ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
          ..invulnerableUntil = Timestamp.fromDateTime(serverNow.add(const Duration(seconds: 5))));

      final me = BattleConverter.fromProto(proto, receivedAt: received).participant('me')!;

      expect(me.isInvulnerable(received.add(const Duration(milliseconds: 4999))), isTrue);
      expect(me.isInvulnerable(received.add(const Duration(seconds: 5))), isFalse);
    });

    test('waits for a rival only while the battle is being created', () {
      bool waiting(battle_proto.BattleStatus status) =>
          BattleConverter.fromProto(battle_proto.BattleObject()
                ..id = 'b1'
                ..status = status)
              .isWaitingForRival;

      expect(waiting(battle_proto.BattleStatus.CREATED), isTrue);
      // Вход в идущую битву: matchmaking отвечает MATCHED — ожидания и бота нет.
      expect(waiting(battle_proto.BattleStatus.MATCHED), isFalse);
      expect(waiting(battle_proto.BattleStatus.STARTED), isFalse);
    });

    test('maps a server snapshot to the client model', () {
      final proto = battle_proto.BattleObject()
        ..id = 'b1'
        ..status = battle_proto.BattleStatus.STARTED
        ..map = (battle_proto.BattleMap()
          ..width = 2000
          ..height = 1500)
        ..participants.add(battle_proto.BattleParticipant()
          ..profileId = 'me'
          ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
          ..connected = true
          ..position = _v(10, 20)
          ..velocity = _v(1, 0)
          ..radius = 18
          ..lives = 4
          ..targetId = 'enemy'
          ..invulnerableUntil = (Timestamp()..seconds = Int64(2000000000)))
        ..participants.add(battle_proto.BattleParticipant()
          ..profileId = 'enemy'
          ..state = battle_proto.ParticipantState.PARTICIPANT_ELIMINATED)
        ..projectiles.add(battle_proto.BattleProjectile()
          ..id = 'p1'
          ..ownerId = 'me'
          ..position = _v(5, 5)
          ..velocity = _v(0, -620)
          ..radius = 5);

      final state = BattleConverter.fromProto(proto);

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

    test('maps an intent to proto', () {
      final proto = BattleConverter.intentToProto(
        const BattleIntent(move: Vec2(0.6, -0.8), aimX: -0.5, switchTarget: TargetSwitch.next, fire: true),
      );

      expect(proto.move.x, closeTo(0.6, 1e-9));
      expect(proto.move.y, closeTo(-0.8, 1e-9));
      expect(proto.aim.x, closeTo(-0.5, 1e-9));
      expect(proto.aim.y, 0);
      expect(proto.switchTarget, battle_proto.TargetSwitch.TARGET_SWITCH_NEXT);
      expect(proto.fire, isTrue);
    });
  });
}
