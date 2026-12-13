import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_join_flow.dart';

/// Какие снимки битвы показывать (TASK-34).
///
/// «Заново» может вернуть игрока в ту же битву (TASK-33): сокет продолжает
/// получать её снимки, где игрок ещё выбывший. Поэтому после [begin] снимки
/// показываются, только когда engine принял BattleStart ([BattleJoinStage.joined]),
/// и первым — снимок, где игрок снова активен (или битва уже завершилась).
/// Снимки других битв не показываются.
class BattleSnapshotGate {
  final String myId;

  /// Ждём первый снимок новой попытки входа.
  bool _awaitingMe = true;

  BattleSnapshotGate(this.myId);

  /// Новая попытка входа (первый вход или «Заново»).
  void begin() => _awaitingMe = true;

  bool accepts(BattleState battle, {required String? battleId, required BattleJoinStage stage}) {
    if (battle.id != battleId || stage != BattleJoinStage.joined) return false;
    if (!_awaitingMe) return true;

    if (battle.isTerminal || battle.participant(myId)?.isActive == true) {
      _awaitingMe = false;
      return true;
    }

    return false;
  }
}
