import 'package:front/features/game/presentation/battle_join_flow.dart';

/// Явный выход (TASK-19): из какой битвы отправить HTTP battle/leave — единственный
/// путь выхода клиента на любой стадии (очередь, подключение, идущая битва).
/// null — выходить не из чего: битвы нет, она завершилась или игрок в ней уже не активен.
String? battleToLeave({
  required String? battleId,
  required BattleJoinStage stage,
  String? viewBattleId,
  bool viewTerminal = false,
  bool meActive = false,
}) {
  if (battleId == null) return null;

  // Снимки битвы уже идут: выходим, только пока игрок в ней активен.
  if (viewBattleId == battleId) return !viewTerminal && meActive ? battleId : null;

  return switch (stage) {
    BattleJoinStage.queued || BattleJoinStage.connecting || BattleJoinStage.joined || BattleJoinStage.unavailable => battleId,
    BattleJoinStage.searching || BattleJoinStage.cancelled || BattleJoinStage.rejected => null,
  };
}
