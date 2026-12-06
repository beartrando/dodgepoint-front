import 'dart:async';

import 'package:front/contracts/proto/common/ping.pb.dart';
import 'package:front/contracts/proto/streaming.pb.dart' as streaming_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';
import 'package:front/infrastructure/websocket/websocket_connection.dart';

/// Ответ streaming на BattleStart: принят — пойдут снимки битвы; нет — engine
/// игрока ещё не принял, start повторяется.
class BattleStartResult {
  final String battleId;
  final bool accepted;

  const BattleStartResult(this.battleId, this.accepted);
}

/// WebSocket-канал битвы со streaming: подключение к сформированной битве
/// (BattleStart), снимки арены, намерения и выход. Вход в бой и очередь — по HTTP.
class BattleChannel extends WebsocketConnection<BattleState> {
  final String profileId;

  /// Как часто отправлять отчёт сетевой телеметрии.
  static const Duration telemetryInterval = Duration(seconds: 10);

  final NetworkTelemetry telemetry;

  Timer? _telemetryTimer;

  /// Номер последнего управляющего пакета по битве (BattleMove.seq): 1, 2, 3, …
  /// в рамках битвы. engine возвращает номер последнего принятого в снимке
  /// (last_intent_seq) — по нему подтверждается сигнал остановки.
  final Map<String, int> _moveSeqs = {};

  final StreamController<BattleStartResult> _startResults = StreamController<BattleStartResult>.broadcast();

  /// Свойства битв (карта): в снимках арены их нет.
  final Map<String, BattleProperties> properties = {};

  Stream<BattleStartResult> get startResults => _startResults.stream;

  BattleChannel(super.config, this.profileId, super.accessToken, {NetworkTelemetry? telemetry})
      : telemetry = telemetry ?? NetworkTelemetry.instance {
    _telemetryTimer = Timer.periodic(telemetryInterval, (_) => _sendTelemetry());
  }

  /// ping раз в секунду: по pong считается RTT.
  @override
  int get heartbeatTimer => 1;

  @override
  String get pathname => 'battle';

  @override
  Uri getWsUri() {
    final uri = super.getWsUri();

    return uri.replace(queryParameters: {...uri.queryParameters, 'profileId': profileId});
  }

  @override
  void messageHandler(List<int> message) {
    try {
      final response = streaming_proto.BattleResponse.fromBuffer(message);

      if (response.hasPong()) {
        telemetry.pongReceived(const TimestampConverter().from(response.pong.timestamp));
      } else if (response.hasBattle()) {
        telemetry.snapshot(response.battle.id, response.battle.tick);
        safeAdd(BattleConverter.fromProto(response.battle, properties: properties[response.battle.id]));
      } else if (response.hasStart()) {
        if (!_startResults.isClosed) {
          _startResults.add(BattleStartResult(response.start.battleId, response.start.accepted));
        }
      } else if (response.hasError()) {
        logger.w('Battle error: ${response.error.code} ${response.error.details}');
      }
    } catch (error, stackTrace) {
      logger.e('Failed to parse battle message', error: error, stackTrace: stackTrace);
    }
  }

  /// Подключиться к сформированной битве. Ответ — в [startResults].
  void start(String battleId) {
    _send(streaming_proto.BattleRequest()..start = (streaming_proto.BattleStart()..battleId = battleId));
  }

  /// Управляющее намерение. Отправляется непрерывно, пока есть ввод; пустое —
  /// сигнал остановки. Возвращает номер пакета; 0 — не отправлено (нет соединения).
  int move(String battleId, BattleIntent intent) {
    if (!isConnected) {
      telemetry.moveDropped();
      return 0;
    }

    final seq = (_moveSeqs[battleId] ?? 0) + 1;
    _moveSeqs[battleId] = seq;

    _send(streaming_proto.BattleRequest()
      ..move = (streaming_proto.BattleMove()
        ..battleId = battleId
        ..intent = BattleConverter.intentToProto(intent)
        ..seq = seq));
    telemetry.moveSent();

    return seq;
  }

  void leave(String battleId) {
    _send(streaming_proto.BattleRequest()..leave = (streaming_proto.BattleLeave()..battleId = battleId));
  }

  @override
  void ping() {
    _send(streaming_proto.BattleRequest()
      ..ping = (Ping()..timestamp = const TimestampConverter().to(DateTime.now())));
    telemetry.pingSent();
  }

  @override
  void connectionLost() => telemetry.connectionLost();

  @override
  Future<void> close() {
    _startResults.close();

    if (_telemetryTimer != null) {
      _telemetryTimer!.cancel();
      _telemetryTimer = null;
      // Последний отчёт: короткая сессия иначе не попадёт в метрики.
      _sendTelemetry();
    }

    return super.close();
  }

  void _sendTelemetry() {
    // Без соединения отчёт не собирается: накопленное уйдёт со следующим.
    if (!isConnected) return;

    _send(streaming_proto.BattleRequest()..telemetry = telemetry.takeReport());
  }

  void _send(streaming_proto.BattleRequest request) {
    if (!sendBytes(request.writeToBuffer())) {
      logger.w('Battle request dropped: WebSocket is not connected');
    }
  }
}
