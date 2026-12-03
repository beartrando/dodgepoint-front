import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:front/contracts/proto/common/error.pb.dart' as error_proto;
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/infrastructure/battle_channel.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

/// Стадия входа в бой.
enum BattleJoinStage {
  /// initBattle ещё не ответил.
  searching,

  /// Битва в очереди: ждём соперников (можно позвать бота).
  queued,

  /// Битва сформирована: ждём карту и подключаемся (BattleStart).
  connecting,

  /// engine принял BattleStart — идут снимки арены.
  joined,

  /// Битва завершилась, не начавшись для игрока (отменена, истекла).
  cancelled,
}

/// Отложенный запуск; в тестах — ручной.
typedef JoinScheduler = Timer Function(Duration delay, void Function() callback);

/// Вход в бой:
///  1. initBattle по HTTP раз в [interval], пока битва в очереди (heartbeat);
///  2. битва сформирована — свойства битвы опрашиваются раз в [interval]
///     (и до конца боя); как только известна карта, по streaming уходит BattleStart;
///  3. отказ engine — повтор через [interval]; после [maxStartRejections]
///     отказов подряд — снова initBattle;
///  4. initBattle с id ответил NOT_FOUND (битва истекла, отменена) — id
///     забывается, следующий initBattle идёт без него (новая битва).
class BattleJoinFlow {
  final Future<BattleProperties?> Function(String? battleId) init;
  final Future<BattleProperties?> Function(String battleId) getProperties;
  final void Function(String battleId) sendStart;

  /// Свежие свойства битвы (карта для снимков).
  final void Function(BattleProperties properties) onProperties;

  final Duration interval;
  final int maxStartRejections;
  final JoinScheduler _schedule;

  final ValueNotifier<BattleJoinStage> stage = ValueNotifier(BattleJoinStage.searching);

  String? _battleId;
  BattleProperties? _properties;
  Timer? _initTimer;
  Timer? _propertiesTimer;
  Timer? _startTimer;
  bool _starting = false;
  int _rejections = 0;
  bool _disposed = false;

  /// Номер попытки: ответы прежних (после [restart]) отбрасываются.
  int _generation = 0;

  BattleJoinFlow({
    required this.init,
    required this.getProperties,
    required this.sendStart,
    required this.onProperties,
    this.interval = const Duration(seconds: 1),
    this.maxStartRejections = 10,
    JoinScheduler? schedule,
  }) : _schedule = schedule ?? Timer.new;

  String? get battleId => _battleId;

  BattleProperties? get properties => _properties;

  /// Первый вход или «Заново»: новая битва.
  void begin() {
    _stopAll();
    _generation++;
    _forgetBattle();
    _pollInit(_generation);
  }

  void _forgetBattle() {
    _propertiesTimer?.cancel();
    _startTimer?.cancel();
    _propertiesTimer = null;
    _startTimer = null;
    _battleId = null;
    _properties = null;
    _rejections = 0;
    _starting = false;
    stage.value = BattleJoinStage.searching;
  }

  /// Ответ streaming на BattleStart.
  void onStartResult(BattleStartResult result) {
    if (_disposed || result.battleId != _battleId || stage.value != BattleJoinStage.connecting) return;

    if (result.accepted) {
      _rejections = 0;
      stage.value = BattleJoinStage.joined;
      return;
    }

    if (++_rejections < maxStartRejections) {
      _startTimer = _schedule(interval, _sendStart);
      return;
    }

    // engine так и не принял игрока: заново через initBattle (та же битва).
    _rejections = 0;
    _starting = false;
    _propertiesTimer?.cancel();
    _propertiesTimer = null;
    _initTimer = _schedule(interval, () => _pollInit(_generation));
  }

  void dispose() {
    _disposed = true;
    _stopAll();
    stage.dispose();
  }

  Future<void> _pollInit(int generation) async {
    _initTimer = null;
    BattleProperties? properties;
    var notFound = false;

    try {
      properties = await init(_battleId);
    } on error_proto.ErrorObject catch (error) {
      _logger.w('initBattle failed: $error');
      notFound = error.code == error_proto.ErrorCode.NOT_FOUND;
    } catch (error) {
      _logger.w('initBattle failed: $error');
    }

    if (_disposed || generation != _generation) return;

    // Битвы с этим id больше нет (истекла в очереди, отменена): ищем новую.
    // Прочие ошибки (сеть, 5xx) — повтор с тем же id.
    if (notFound && _battleId != null) {
      _forgetBattle();
    }

    if (properties == null) {
      _initTimer = _schedule(interval, () => _pollInit(generation));
      return;
    }

    _battleId = properties.id;
    _apply(properties);

    if (properties.isQueued) {
      stage.value = BattleJoinStage.queued;
      _initTimer = _schedule(interval, () => _pollInit(generation));
    } else if (properties.isFormed) {
      stage.value = BattleJoinStage.connecting;
      _maybeStart();
      _propertiesTimer ??= _schedule(interval, () => _pollProperties(generation));
    } else {
      stage.value = BattleJoinStage.cancelled;
    }
  }

  Future<void> _pollProperties(int generation) async {
    _propertiesTimer = null;
    final battleId = _battleId;
    if (battleId == null) return;

    BattleProperties? properties;

    try {
      properties = await getProperties(battleId);
    } catch (error) {
      _logger.w('getBattleProperties failed: $error');
    }

    if (_disposed || generation != _generation) return;

    if (properties != null && properties.id == battleId) {
      _apply(properties);

      if (properties.isTerminal) {
        if (stage.value != BattleJoinStage.joined) {
          _stopAll();
          stage.value = BattleJoinStage.cancelled;
        }
        return;
      }

      _maybeStart();
    }

    if (_initTimer == null) {
      _propertiesTimer = _schedule(interval, () => _pollProperties(generation));
    }
  }

  void _apply(BattleProperties properties) {
    _properties = properties;
    onProperties(properties);
  }

  void _maybeStart() {
    if (_starting || stage.value != BattleJoinStage.connecting || _properties?.hasMap != true) return;

    _starting = true;
    _sendStart();
  }

  void _sendStart() {
    _startTimer = null;
    final battleId = _battleId;
    if (_disposed || battleId == null || stage.value != BattleJoinStage.connecting) return;

    sendStart(battleId);
  }

  void _stopAll() {
    _initTimer?.cancel();
    _propertiesTimer?.cancel();
    _startTimer?.cancel();
    _initTimer = null;
    _propertiesTimer = null;
    _startTimer = null;
  }
}
