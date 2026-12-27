import 'dart:async';

import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/presentation/game_controls.dart';

/// Отправляет намерения непрерывным потоком: раз в [interval], пока есть ввод.
///
/// Сигнал остановки (DODGEPOINT-17): ввод прекратился — отправляется пустое
/// намерение (engine гасит скорость). Сервер держит намерение 1 с, поэтому без
/// сигнала игрок ехал бы после отпускания джойстика до 1 с. Сигнал повторяется
/// каждые [interval] (каждый повтор — новый пакет со своим номером), пока сервер
/// его не подтвердил: в снимке у своего участника номер последнего принятого
/// пакета ([acknowledgedSeq], `last_intent_seq`) ≥ номера любого отправленного
/// сигнала. Не больше [maxStopRepeats] пакетов: дальше подтверждения ждать
/// бессмысленно (участник выбыл, битва закончилась), а намерение на сервере
/// и так истечёт.
///
/// Появился ввод — повтор прекращается, идёт обычный поток.
class IntentSender {
  /// Сколько раз слать сигнал остановки без подтверждения: 10 × 100 мс = 1 с,
  /// как срок намерения на сервере (BATTLE_INTENT_DURATION).
  static const int maxStopRepeats = 10;

  final GameControls controls;
  final Duration interval;

  /// Можно ли сейчас управлять (битва идёт, игрок активен).
  final bool Function() canSend;

  /// Отправить намерение. Возвращает номер пакета (BattleMove.seq); 0 — не отправлено.
  final int Function(BattleIntent intent) send;

  /// Номер последнего принятого сервером пакета своего участника из последнего снимка.
  final int Function() acknowledgedSeq;

  /// Задержка «начало ввода → пакет отправлен», мс (DODGEPOINT-32).
  final void Function(int ms)? onInputLatency;

  Timer? _timer;

  /// Последний отправленный пакет был с вводом: при его прекращении нужен сигнал остановки.
  bool _moving = false;

  /// Серверу уже сказано, что у клиента есть кнопка выстрела.
  bool _greeted = false;

  /// Сигнал остановки повторяется (ещё не подтверждён и предел не исчерпан).
  bool _stopping = false;

  /// Сколько пакетов сигнала остановки отправлено в текущем повторе.
  int _stopRepeats = 0;

  /// Наименьший номер отправленного сигнала остановки: подтверждён любой из них —
  /// значит, подтверждён и этот (номера растут).
  int _firstStopSeq = 0;

  IntentSender({
    required this.controls,
    required this.canSend,
    required this.send,
    required this.acknowledgedSeq,
    this.onInputLatency,
    this.interval = const Duration(milliseconds: 100),
  }) {
    // Тап «взять оружие» (DODGEPOINT-38) уходит сразу.
    controls.onPick = flush;
  }

  /// Сигнал остановки ещё повторяется.
  bool get isStopping => _stopping;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => flush());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void flush() {
    if (!canSend()) {
      _greeted = false;
      // Управление пропало во время ввода — один сигнал остановки (если соединение
      // есть, сервер его примет или отклонит; намерение в любом случае истечёт).
      if (_moving) {
        _moving = false;
        _stopping = false;
        send(const BattleIntent());
      }
      return;
    }

    // Вошёл в бой — сразу пустое намерение: пока его нет, сервер стреляет за игрока сам, как за
    // старый клиент без кнопки (TASK-248).
    if (!_greeted) {
      _greeted = true;
      _moving = true;
    }

    final intent = controls.takeIntent();

    if (!intent.isIdle) {
      _stopping = false;
      _moving = true;
      if (send(intent) > 0) {
        final latency = controls.takeInputLatencyMs();
        if (latency != null) onInputLatency?.call(latency);
      }
      return;
    }

    if (_moving) {
      _moving = false;
      _stopping = true;
      _stopRepeats = 0;
      _firstStopSeq = 0;
    }

    if (_stopping) _repeatStop();
  }

  /// Остановиться сейчас (пауза приложения, выход): сбросить ввод и начать сигнал остановки.
  void stopNow() {
    controls.reset();
    flush();
  }

  void _repeatStop() {
    if (_firstStopSeq > 0 && acknowledgedSeq() >= _firstStopSeq) {
      _stopping = false;
      return;
    }

    if (_stopRepeats >= maxStopRepeats) {
      _stopping = false;
      return;
    }

    final seq = send(const BattleIntent());
    _stopRepeats++;

    if (_firstStopSeq == 0 && seq > 0) _firstStopSeq = seq;
  }
}
