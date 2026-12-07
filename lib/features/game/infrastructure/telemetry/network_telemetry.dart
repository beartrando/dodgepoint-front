import 'package:flutter/foundation.dart';
import 'package:front/contracts/proto/streaming.pb.dart' as streaming_proto;
import 'package:front/infrastructure/app/app_version.dart';

/// Телеметрия клиента: копит измерения между отчётами и отдаёт их одним
/// [streaming_proto.ClientTelemetry]. streaming публикует отчёты как метрики клиента.
///
/// Сеть (снимки, RTT, пакеты), а также то, что видит игрок (DODGEPOINT-32):
/// кадры, сглаживание, задержка ввода и контекст (сеть, устройство, фон, битва).
///
/// Один экземпляр на приложение ([instance]): канал битвы живёт только на
/// игровом экране, а потеря соединения должна дойти со следующим каналом.
class NetworkTelemetry {
  static final NetworkTelemetry instance = NetworkTelemetry();

  /// Интервал больше этого — пауза (нет битвы), а не интервал между снимками.
  static const int maxSnapshotIntervalMs = 1000;

  /// Предел выборок одного типа в отчёте.
  static const int maxSamples = 1000;

  /// Кадр дольше этого — «длинный» (заметное подтормаживание), мс.
  static const double longFrameMs = 50;

  final int Function() _nowMs;

  NetworkTelemetry({int Function()? nowMs}) : _nowMs = nowMs ?? _monotonicMs, _periodStartedAt = (nowMs ?? _monotonicMs)();

  static final Stopwatch _clock = Stopwatch()..start();

  static int _monotonicMs() => _clock.elapsedMilliseconds;

  int _periodStartedAt;
  final List<double> _rttMs = [];
  final List<double> _snapshotIntervalMs = [];
  int _pingsSent = 0;
  int _pongsReceived = 0;
  int _snapshotsReceived = 0;
  int _snapshotsMissed = 0;
  int _snapshotsStale = 0;
  int _movesSent = 0;
  int _movesDropped = 0;
  int _connectionsLost = 0;

  // Рендер.
  final List<double> _frameBuildMs = [];
  final List<double> _frameRasterMs = [];
  int _frames = 0;
  int _framesJanky = 0;
  int _framesLong = 0;
  double _refreshRateHz = 0;

  // Сглаживание.
  final List<double> _correctionSelf = [];
  final List<double> _correctionOthers = [];
  int _correctionSnaps = 0;
  final List<double> _extrapolationMs = [];
  int _extrapolationClamped = 0;
  final List<double> _clockLatenessMs = [];
  int _clockResets = 0;

  // Ввод.
  final List<double> _inputLatencyMs = [];
  final List<double> _moveAckMs = [];

  // Контекст: сеть и устройство не сбрасываются между отчётами.
  String _network = 'unknown';
  int _networkChanges = 0;
  String _deviceModel = '';
  int _cpuCores = 0;
  int _backgroundMs = 0;
  int? _backgroundSince;
  int _battleHumans = 0;
  int _battleBots = 0;
  String _battleId = '';
  int _tickFrom = 0;
  int _tickTo = 0;

  /// Последний tick и время его прихода по битвам.
  final Map<String, ({int tick, int at})> _lastSnapshot = {};

  void pingSent() => _pingsSent++;

  /// pong с временем отправки ping (часы этого же устройства).
  void pongReceived(DateTime sentAt, {DateTime? now}) {
    _pongsReceived++;

    final rtt = (now ?? DateTime.now()).difference(sentAt).inMicroseconds / 1000;
    if (rtt >= 0) _add(_rttMs, rtt);
  }

  /// Снимок битвы. tick = 0 — снимок не с шага симуляции, в последовательность не входит.
  void snapshot(String battleId, int tick) {
    if (tick <= 0) return;

    _snapshotsReceived++;

    if (battleId != _battleId || _tickFrom == 0) {
      _battleId = battleId;
      _tickFrom = tick;
    }
    _tickTo = tick;

    final now = _nowMs();
    final last = _lastSnapshot[battleId];
    _lastSnapshot[battleId] = (tick: tick, at: now);

    if (last == null) return;

    if (tick <= last.tick) {
      _snapshotsStale++;
    } else if (tick > last.tick + 1) {
      _snapshotsMissed += tick - last.tick - 1;
    }

    final interval = now - last.at;
    if (interval <= maxSnapshotIntervalMs) _add(_snapshotIntervalMs, interval.toDouble());
  }

  /// Активные участники битвы по последнему снимку.
  void battleSize({required int humans, required int bots}) {
    _battleHumans = humans;
    _battleBots = bots;
  }

  void moveSent() => _movesSent++;

  void moveDropped() => _movesDropped++;

  void connectionLost() => _connectionsLost++;

  /// Кадр Flutter: build и raster, мс; [totalMs] — полное время кадра против бюджета экрана.
  void frame({required double buildMs, required double rasterMs, required double totalMs}) {
    _frames++;
    _add(_frameBuildMs, buildMs);
    _add(_frameRasterMs, rasterMs);

    final budget = _refreshRateHz > 0 ? 1000 / _refreshRateHz : 1000 / 60;
    if (totalMs > budget) _framesJanky++;
    if (totalMs > longFrameMs) _framesLong++;
  }

  /// Поправка позиции участника при новом снимке, игровые единицы.
  void correction(double distance, {required bool self, required bool snapped}) {
    _add(self ? _correctionSelf : _correctionOthers, distance);
    if (snapped) _correctionSnaps++;
  }

  /// Насколько отрисовка своего участника ушла от снимка, мс.
  void extrapolation(double ms, {required bool clamped}) {
    _add(_extrapolationMs, ms);
    if (clamped) _extrapolationClamped++;
  }

  /// Снимок пришёл позже ожидаемого часами воспроизведения на [ms] (отрицательное — раньше).
  void clockLateness(double ms) => _add(_clockLatenessMs, ms);

  void clockReset() => _clockResets++;

  /// Касание → пакет отправлен, мс.
  void inputLatency(double ms) {
    if (ms >= 0) _add(_inputLatencyMs, ms);
  }

  /// Пакет отправлен → engine подтвердил его в снимке, мс.
  void moveAcknowledged(double ms) {
    if (ms >= 0) _add(_moveAckMs, ms);
  }

  /// Тип сети. Смена — после первого известного значения.
  void network(String kind) {
    if (kind == _network) return;
    if (_network != 'unknown') _networkChanges++;
    _network = kind;
  }

  void device({String? model, int? cpuCores, double? refreshRateHz}) {
    if (model != null) _deviceModel = model;
    if (cpuCores != null) _cpuCores = cpuCores;
    if (refreshRateHz != null && refreshRateHz > 0) _refreshRateHz = refreshRateHz;
  }

  /// Приложение ушло в фон.
  void background() => _backgroundSince ??= _nowMs();

  /// Приложение вернулось: время в фоне учитывается, а интервал между снимками
  /// через фон в статистику не попадает.
  void foreground() {
    final since = _backgroundSince;
    if (since == null) return;

    _backgroundSince = null;
    _backgroundMs += _nowMs() - since;
    _lastSnapshot.clear();
  }

  /// Отчёт за период с прошлого вызова; накопленное сбрасывается.
  streaming_proto.ClientTelemetry takeReport() {
    final now = _nowMs();

    // Фон, не закончившийся к отчёту, делится между периодами.
    final since = _backgroundSince;
    if (since != null) {
      _backgroundMs += now - since;
      _backgroundSince = now;
    }

    final report = streaming_proto.ClientTelemetry(
      platform: platformName(),
      appVersion: appVersion,
      periodMs: now - _periodStartedAt,
      rttMs: _rttMs,
      snapshotIntervalMs: _snapshotIntervalMs,
      pingsSent: _pingsSent,
      pongsReceived: _pongsReceived,
      snapshotsReceived: _snapshotsReceived,
      snapshotsMissed: _snapshotsMissed,
      snapshotsStale: _snapshotsStale,
      movesSent: _movesSent,
      movesDropped: _movesDropped,
      connectionsLost: _connectionsLost,
      frameBuildMs: _frameBuildMs,
      frameRasterMs: _frameRasterMs,
      frames: _frames,
      framesJanky: _framesJanky,
      framesLong: _framesLong,
      refreshRateHz: _refreshRateHz,
      correctionSelf: _correctionSelf,
      correctionOthers: _correctionOthers,
      correctionSnaps: _correctionSnaps,
      extrapolationMs: _extrapolationMs,
      extrapolationClamped: _extrapolationClamped,
      clockLatenessMs: _clockLatenessMs,
      clockResets: _clockResets,
      inputLatencyMs: _inputLatencyMs,
      moveAckMs: _moveAckMs,
      network: _network,
      networkChanges: _networkChanges,
      deviceModel: _deviceModel,
      cpuCores: _cpuCores,
      backgroundMs: _backgroundMs,
      battleHumans: _battleHumans,
      battleBots: _battleBots,
      battleId: _battleId,
      tickFrom: _tickFrom,
      tickTo: _tickTo,
    );

    _periodStartedAt = now;
    for (final samples in [
      _rttMs, _snapshotIntervalMs, _frameBuildMs, _frameRasterMs, _correctionSelf, _correctionOthers,
      _extrapolationMs, _clockLatenessMs, _inputLatencyMs, _moveAckMs,
    ]) {
      samples.clear();
    }
    _pingsSent = 0;
    _pongsReceived = 0;
    _snapshotsReceived = 0;
    _snapshotsMissed = 0;
    _snapshotsStale = 0;
    _movesSent = 0;
    _movesDropped = 0;
    _connectionsLost = 0;
    _frames = 0;
    _framesJanky = 0;
    _framesLong = 0;
    _correctionSnaps = 0;
    _extrapolationClamped = 0;
    _clockResets = 0;
    _networkChanges = 0;
    _backgroundMs = 0;
    // Диапазон тиков следующего периода начинается со следующего снимка.
    _tickFrom = 0;
    _tickTo = 0;
    _lastSnapshot.removeWhere((_, last) => now - last.at > maxSnapshotIntervalMs * 60);

    return report;
  }

  void _add(List<double> samples, double value) {
    if (samples.length < maxSamples) samples.add(value);
  }

  /// Платформа клиента: android, ios, web, linux, macos, windows.
  static String platformName() => kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase();
}
