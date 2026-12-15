import 'package:flutter/material.dart';
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Подпись и цвет итога участника (TASK-59).
abstract final class ExitReasonText {
  static String label(S s, ExitReason reason) => switch (reason) {
    ExitReason.inBattle => s.exitInBattle,
    ExitReason.eliminated => s.exitEliminated,
    ExitReason.left => s.exitLeft,
    ExitReason.disconnected => s.exitDisconnected,
    ExitReason.idle => s.exitIdle,
    ExitReason.notStarted => s.exitNotStarted,
    ExitReason.battleFinished => s.exitBattleFinished,
  };

  static Color color(ExitReason reason) => switch (reason) {
    ExitReason.battleFinished => const Color(0xFF66BB6A),
    ExitReason.inBattle => const Color(0xFF42A5F5),
    ExitReason.eliminated => const Color(0xFFEF5350),
    _ => const Color(0xFFB0BEC5),
  };

  static String duration(S s, Duration d) =>
      s.historyDuration(d.inMinutes, d.inSeconds % 60);
}
