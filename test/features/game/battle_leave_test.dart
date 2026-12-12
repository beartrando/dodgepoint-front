import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/battle_join_flow.dart';
import 'package:front/features/game/presentation/battle_leave.dart';

void main() {
  group('battleToLeave (TASK-19): явный выход только по HTTP', () {
    test('битвы нет — выходить не из чего', () {
      expect(battleToLeave(battleId: null, stage: BattleJoinStage.queued), isNull);
    });

    test('очередь, подключение и принятый BattleStart до первого снимка — выход из этой битвы', () {
      for (final stage in [BattleJoinStage.queued, BattleJoinStage.connecting, BattleJoinStage.joined]) {
        expect(battleToLeave(battleId: 'b1', stage: stage), 'b1', reason: '$stage');
      }
    });

    test('поиск и отменённая битва — выхода нет', () {
      expect(battleToLeave(battleId: 'b1', stage: BattleJoinStage.searching), isNull);
      expect(battleToLeave(battleId: 'b1', stage: BattleJoinStage.cancelled), isNull);
    });

    test('идущая битва: активный игрок выходит', () {
      expect(
        battleToLeave(battleId: 'b1', stage: BattleJoinStage.joined, viewBattleId: 'b1', meActive: true),
        'b1',
      );
    });

    test('идущая битва: выбывший или вышедший и завершённая битва — выхода нет', () {
      expect(battleToLeave(battleId: 'b1', stage: BattleJoinStage.joined, viewBattleId: 'b1'), isNull);
      expect(
        battleToLeave(
          battleId: 'b1',
          stage: BattleJoinStage.joined,
          viewBattleId: 'b1',
          viewTerminal: true,
          meActive: true,
        ),
        isNull,
      );
    });
  });
}
