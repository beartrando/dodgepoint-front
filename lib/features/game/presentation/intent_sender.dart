import 'dart:async';

import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/presentation/game_controls.dart';

/// Отправляет намерения непрерывным потоком: раз в [interval], пока есть ввод.
/// Нет ввода — нет пакетов (на сервере это означает «нет воздействия»).
class IntentSender {
  final GameControls controls;
  final Duration interval;

  /// Можно ли сейчас управлять (битва идёт, игрок активен).
  final bool Function() canSend;

  final void Function(BattleIntent intent) send;

  Timer? _timer;

  IntentSender({
    required this.controls,
    required this.canSend,
    required this.send,
    this.interval = const Duration(milliseconds: 100),
  });

  void start() {
    _timer ??= Timer.periodic(interval, (_) => flush());
    controls.onAction = flush;
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    controls.onAction = null;
  }

  void flush() {
    if (!canSend()) return;

    final intent = controls.takeIntent();
    if (!intent.isIdle) send(intent);
  }
}
