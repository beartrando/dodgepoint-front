import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_join_flow.dart';
import 'package:front/features/game/presentation/battle_snapshot_gate.dart';

BattleState _snapshot({String id = 'b1', ParticipantState? me, BattleStatus status = BattleStatus.started}) => BattleState(
      id: id,
      status: status,
      mapWidth: 2000,
      mapHeight: 2000,
      participants: [
        if (me != null)
          BattleParticipant(
            profileId: 'me',
            state: me,
            connected: true,
            position: Vec2.zero,
            velocity: Vec2.zero,
            radius: 18,
            lives: me == ParticipantState.active ? 5 : 0,
            invulnerableUntil: null,
            targetId: null,
            aim: Vec2.zero,
          ),
      ],
      projectiles: const [],
      pickups: const [],
      receivedAt: DateTime.utc(2026),
    );

/// TASK-34: «Заново» в ту же битву (TASK-33) — снимки до приёма engine не показываются.
void main() {
  group('BattleSnapshotGate', () {
    test('Play Again into the same battle: stale eliminated snapshots are skipped until engine accepts and I am active', () {
      final gate = BattleSnapshotGate('me');

      expect(gate.accepts(_snapshot(me: ParticipantState.active), battleId: 'b1', stage: BattleJoinStage.joined), isTrue);
      expect(gate.accepts(_snapshot(me: ParticipantState.eliminated), battleId: 'b1', stage: BattleJoinStage.joined), isTrue);

      gate.begin();

      // Ещё ищем/подключаемся: снимки той же битвы не показываются.
      expect(gate.accepts(_snapshot(me: ParticipantState.eliminated), battleId: null, stage: BattleJoinStage.searching), isFalse);
      expect(gate.accepts(_snapshot(me: ParticipantState.eliminated), battleId: 'b1', stage: BattleJoinStage.connecting), isFalse);

      // engine принял, но запоздавший снимок ещё со старой записью игрока.
      expect(gate.accepts(_snapshot(me: ParticipantState.eliminated), battleId: 'b1', stage: BattleJoinStage.joined), isFalse);
      expect(gate.accepts(_snapshot(), battleId: 'b1', stage: BattleJoinStage.joined), isFalse);

      expect(gate.accepts(_snapshot(me: ParticipantState.active), battleId: 'b1', stage: BattleJoinStage.joined), isTrue);
      // Дальше — все снимки битвы, в том числе новое выбывание.
      expect(gate.accepts(_snapshot(me: ParticipantState.eliminated), battleId: 'b1', stage: BattleJoinStage.joined), isTrue);
    });

    test('snapshots of another battle are never shown', () {
      final gate = BattleSnapshotGate('me');

      expect(gate.accepts(_snapshot(id: 'old', me: ParticipantState.active), battleId: 'b2', stage: BattleJoinStage.joined), isFalse);
    });

    test('battle finished right after the start is shown without my participant', () {
      final gate = BattleSnapshotGate('me');

      expect(gate.accepts(_snapshot(status: BattleStatus.finished), battleId: 'b1', stage: BattleJoinStage.joined), isTrue);
    });
  });
}
