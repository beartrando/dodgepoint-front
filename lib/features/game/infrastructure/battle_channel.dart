import 'dart:async';

import 'package:front/app_game.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/contracts/proto/common/ping.pb.dart';
import 'package:front/contracts/proto/streaming.pb.dart' as streaming_proto;
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/ghost_pickups.dart';
import 'package:front/features/game/infrastructure/known_fighters.dart';
import 'package:front/features/game/infrastructure/known_pickups.dart';
import 'package:front/features/game/infrastructure/known_projectiles.dart';
import 'package:front/features/game/infrastructure/latest_snapshot.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';
import 'package:front/infrastructure/auth/value_objects/access_token.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';
import 'package:front/infrastructure/websocket/websocket_connection.dart';
import 'package:front/features/game/infrastructure/wire_battle.dart';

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

  /// Как часто отправлять отчёт телеметрии: раз в 5 с, чтобы по одной игре
  /// набирались гистограммы (DODGEPOINT-32).
  static const Duration telemetryInterval = Duration(seconds: 5);

  /// Сколько неподтверждённых пакетов помнить для задержки подтверждения.
  static const int maxPendingAcks = 64;

  final NetworkTelemetry telemetry;

  Timer? _telemetryTimer;

  final _fighters = KnownFighters();
  final _pickups = KnownPickups();
  final _projectiles = KnownProjectiles();
  final _ghosts = GhostPickups();
  final _latest = LatestSnapshot();

  /// Вернулись в бой, а снимка после этого ещё не показали.
  bool _resumed = false;

  /// Битва, в которую возвращаемся после обрыва (TASK-220): её лутбоксы известны, полный
  /// список не нужен — просим участками. До первого снимка.
  String? _resuming;

  /// Лутбоксы участками — только там, где нет снарядов: их участками не шлют.
  final bool sections;

  /// Номер последнего управляющего пакета по битве (BattleMove.seq): 1, 2, 3, …
  /// в рамках битвы. engine возвращает номер последнего принятого в снимке
  /// (last_intent_seq) — по нему подтверждается сигнал остановки.
  final Map<String, int> _moveSeqs = {};

  /// Когда отправлен пакет (seq → мс по монотонным часам) текущей битвы:
  /// по last_intent_seq в снимке — задержка подтверждения engine.
  final Map<int, int> _sentAt = {};
  String? _sentBattleId;

  static final Stopwatch _clock = Stopwatch()..start();

  final StreamController<BattleStartResult> _startResults = StreamController<BattleStartResult>.broadcast();

  /// На сколько отстают снимки: наблюдателю и выбывшему игроку — против подсматривания (TASK-255).
  Duration delay = Duration.zero;

  /// Параметры боя сменили (TASK-252): свойства битвы пора перечитать. Зовётся на каждый такой снимок.
  void Function(String battleId)? onArenaChanged;

  /// Свойства битв (карта, колонны, правила мечей): в снимках арены их нет.
  final Map<String, BattleProperties> properties = {};

  Stream<BattleStartResult> get startResults => _startResults.stream;

  BattleChannel(super.config, this.profileId, super.accessToken, {NetworkTelemetry? telemetry, this.renewToken, bool? sections})
      : telemetry = telemetry ?? NetworkTelemetry.instance,
        sections = sections ?? appGame == AppGame.spinSword {
    _telemetryTimer = Timer.periodic(telemetryInterval, (_) => _sendTelemetry());
  }

  /// ping раз в секунду: по pong считается RTT.
  @override
  int get heartbeatTimer => 1;

  /// pong приходит раз в секунду: пять секунд тишины — связи нет (TASK-196).
  @override
  Duration get silenceLimit => const Duration(seconds: 5);

  /// Свежий токен для переподключения; нет — прежний.
  final Future<AccessToken> Function()? renewToken;

  @override
  Future<void> reconnect() async {
    _ghosts.refreshed();
    if (sections) _resuming = _pickups.battleId;
    final renew = renewToken;
    if (renew != null) accessToken = await renew();
    await super.reconnect();
  }

  @override
  String get pathname => 'battle';

  @override
  Uri getWsUri() {
    final uri = super.getWsUri();

    // client — тип клиента для метрик streaming (DODGEPOINT-31): платформа.
    return uri.replace(queryParameters: {
      ...uri.queryParameters,
      'profileId': profileId,
      'client': NetworkTelemetry.platformName(),
    });
  }

  @override
  void messageHandler(List<int> message) {
    try {
      final response = streaming_proto.BattleResponse.fromBuffer(message);

      if (response.hasPong()) {
        telemetry.pongReceived(const TimestampConverter().from(response.pong.timestamp));
      } else if (response.hasBattle()) {
        delay = Duration(milliseconds: response.delayMs);
        if (_resuming == response.battle.id && response.battle.pickupChanges) _resumed = true;
        _resuming = null;
        final arena = properties[response.battle.id]?.arena ?? const BattleArena();
        _fighters.apply(response.battle, arena);
        unwireBattle(response.battle, _fighters.nameOf);
        final version = response.battle.mapVersion;
        if (version != 0 && version != arena.version) onArenaChanged?.call(response.battle.id);
        telemetry.snapshot(response.battle.id, response.battle.tick);
        _observeBattle(response.battle);
        // Изменения лутбоксов и снарядов — из каждого снимка, а собирается и показывается только последний.
        final receivedAt = DateTime.now();
        final pickups = _pickups.apply(response.battle);
        final projectiles = _projectiles.apply(response.battle);
        _latest.add(response.battle.id, () {
          final battle = BattleConverter.fromProto(
            response.battle,
            properties: properties[response.battle.id],
            receivedAt: receivedAt,
            pickups: pickups,
            projectiles: projectiles,
          );
          safeAdd(battle);
          if (!sections) return;
          _sync(battle, resumed: _resumed);
          _resumed = false;
        });
      } else if (response.hasSection()) {
        _pickups.section(response.section);
        if (response.section.rest == 0) _ghosts.refreshed();
      } else if (response.hasStart()) {
        delay = Duration(milliseconds: response.start.delayMs);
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

  /// Лутбоксы разошлись с сервером (TASK-220): вернулись после обрыва или наехали на призрак —
  /// просим их участками, по спирали от своего места.
  void _sync(BattleState battle, {required bool resumed}) {
    final me = battle.participant(profileId);
    if (!_ghosts.observe(me, battle.pickups, DateTime.now(), missed: resumed)) return;

    // Зритель своего места не имеет — от первого игрока.
    final at = (me ?? battle.participants.firstOrNull)?.position ?? Vec2.zero;
    _send(streaming_proto.BattleRequest()
      ..sync = (streaming_proto.BattleSync()
        ..battleId = battle.id
        ..position = (battle_proto.Vec2()
          ..x = at.x
          ..y = at.y)));
  }

  /// Подключиться к сформированной битве. Ответ — в [startResults].
  void start(String battleId) {
    _send(streaming_proto.BattleRequest()..start = (streaming_proto.BattleStart()
      ..battleId = battleId
      ..pickupChanges = true
      ..projectileChanges = true
      ..pickupSections = sections
      ..resume = _resuming == battleId));
  }

  /// Смотреть битву, не участвуя (TASK-99): пойдут её снимки.
  void watch(String battleId) {
    _send(streaming_proto.BattleRequest()..watch = (streaming_proto.BattleWatch()
      ..battleId = battleId
      ..pickupChanges = true
      ..projectileChanges = true
      ..pickupSections = sections
      ..resume = _resuming == battleId));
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

    if (_sentBattleId != battleId) {
      _sentBattleId = battleId;
      _sentAt.clear();
    }
    if (_sentAt.length >= maxPendingAcks) _sentAt.remove(_sentAt.keys.first);
    _sentAt[seq] = _clock.elapsedMilliseconds;

    _send(streaming_proto.BattleRequest()
      ..move = (streaming_proto.BattleMove()
        ..battleId = battleId
        ..intent = BattleConverter.intentToProto(intent)
        ..seq = seq));
    telemetry.moveSent();

    return seq;
  }

  /// Какая песня заиграла в бою (TASK-309): сервер пишет её в лог.
  void music(String battleId, String track) {
    _send(streaming_proto.BattleRequest()..music = (streaming_proto.BattleMusic()
      ..battleId = battleId
      ..track = track));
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

  /// Свой участник в снимке: подтверждение пакетов и размер битвы для телеметрии.
  void _observeBattle(battle_proto.BattleObject battle) {
    final bots = properties[battle.id]?.botIds.toSet() ?? const <String>{};
    var humans = 0;
    var botCount = 0;

    for (final participant in battle.participants) {
      if (participant.state == battle_proto.ParticipantState.PARTICIPANT_ACTIVE) {
        if (bots.contains(participant.profileId)) {
          botCount++;
        } else {
          humans++;
        }
      }

      if (participant.profileId == profileId && battle.id == _sentBattleId) {
        _acknowledge(participant.lastIntentSeq);
      }
    }

    telemetry.battleSize(humans: humans, bots: botCount);
  }

  /// engine применил пакеты до [seq]: задержка — для самого пакета [seq].
  void _acknowledge(int seq) {
    if (seq <= 0 || _sentAt.isEmpty) return;

    final sentAt = _sentAt[seq];
    if (sentAt != null) telemetry.moveAcknowledged((_clock.elapsedMilliseconds - sentAt).toDouble());

    _sentAt.removeWhere((sent, _) => sent <= seq);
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
