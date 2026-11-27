import 'dart:async';

import 'package:front/contracts/proto/common/ping.pb.dart';
import 'package:front/contracts/proto/streaming.pb.dart' as streaming_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';
import 'package:front/infrastructure/websocket/websocket_connection.dart';

/// WebSocket-канал битвы со streaming: получает снимки битвы, отправляет
/// подбор битвы, намерения, выход и запрос бота.
class BattleChannel extends WebsocketConnection<BattleState> {
  final String profileId;

  /// Как часто отправлять отчёт сетевой телеметрии.
  static const Duration telemetryInterval = Duration(seconds: 10);

  final NetworkTelemetry telemetry;

  Timer? _telemetryTimer;

  /// Номер последнего управляющего пакета в рамках соединения (BattleMove.seq).
  int _moveSeq = 0;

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
        safeAdd(BattleConverter.fromProto(response.battle));
      } else if (response.hasError()) {
        logger.w('Battle error: ${response.error.code} ${response.error.details}');
      }
    } catch (error, stackTrace) {
      logger.e('Failed to parse battle message', error: error, stackTrace: stackTrace);
    }
  }

  /// Подобрать битву: matchmaking посадит в неполную битву или создаст новую.
  void init([String? battleId]) {
    final request = streaming_proto.BattleInit();

    if (battleId != null) {
      request.battleId = battleId;
    }

    _send(streaming_proto.BattleRequest()..init = request);
  }

  /// Управляющее намерение. Отправляется непрерывно, пока есть ввод.
  void move(String battleId, BattleIntent intent) {
    if (!isConnected) {
      telemetry.moveDropped();
      return;
    }

    _send(streaming_proto.BattleRequest()
      ..move = (streaming_proto.BattleMove()
        ..battleId = battleId
        ..intent = BattleConverter.intentToProto(intent)
        ..seq = ++_moveSeq));
    telemetry.moveSent();
  }

  void leave(String battleId) {
    _send(streaming_proto.BattleRequest()..leave = (streaming_proto.BattleLeave()..battleId = battleId));
  }

  void connectBot(String battleId) {
    _send(streaming_proto.BattleRequest()
      ..connectBot = (streaming_proto.BattleJoinBot()..battleId = battleId));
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
