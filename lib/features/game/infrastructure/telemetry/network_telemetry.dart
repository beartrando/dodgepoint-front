import 'package:flutter/foundation.dart';
import 'package:front/contracts/proto/streaming.pb.dart' as streaming_proto;
import 'package:front/infrastructure/app/app_version.dart';

/// Сетевая телеметрия клиента: копит измерения между отчётами и отдаёт их
/// одним [streaming_proto.ClientTelemetry]. streaming публикует отчёты как
/// метрики клиента.
///
/// Один экземпляр на приложение ([instance]): канал битвы живёт только на
/// игровом экране, а потеря соединения должна дойти со следующим каналом.
class NetworkTelemetry {
  static final NetworkTelemetry instance = NetworkTelemetry();

  /// Интервал больше этого — пауза (нет битвы), а не интервал между снимками.
  static const int maxSnapshotIntervalMs = 1000;

  /// Предел выборок одного типа в отчёте.
  static const int maxSamples = 1000;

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

  void moveSent() => _movesSent++;

  void moveDropped() => _movesDropped++;

  void connectionLost() => _connectionsLost++;

  /// Отчёт за период с прошлого вызова; накопленное сбрасывается.
  streaming_proto.ClientTelemetry takeReport() {
    final now = _nowMs();

    final report = streaming_proto.ClientTelemetry(
      platform: _platform(),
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
    );

    _periodStartedAt = now;
    _rttMs.clear();
    _snapshotIntervalMs.clear();
    _pingsSent = 0;
    _pongsReceived = 0;
    _snapshotsReceived = 0;
    _snapshotsMissed = 0;
    _snapshotsStale = 0;
    _movesSent = 0;
    _movesDropped = 0;
    _connectionsLost = 0;
    _lastSnapshot.removeWhere((_, last) => now - last.at > maxSnapshotIntervalMs * 60);

    return report;
  }

  void _add(List<double> samples, double value) {
    if (samples.length < maxSamples) samples.add(value);
  }

  static String _platform() => kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase();
}
