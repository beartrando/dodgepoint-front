import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';

void main() {
  late int now;
  late NetworkTelemetry telemetry;

  setUp(() {
    now = 1000;
    telemetry = NetworkTelemetry(nowMs: () => now);
  });

  test('counts tick gaps, stale snapshots and intervals', () {
    telemetry.snapshot('b', 1);
    now += 50;
    telemetry.snapshot('b', 2);
    now += 150;
    telemetry.snapshot('b', 5); // пропущены 3 и 4
    now += 50;
    telemetry.snapshot('b', 5); // не новее

    final report = telemetry.takeReport();

    expect(report.snapshotsReceived, 4);
    expect(report.snapshotsMissed, 2);
    expect(report.snapshotsStale, 1);
    expect(report.snapshotIntervalMs, [50, 150, 50]);
  });

  test('ignores snapshots outside the simulation sequence and long pauses', () {
    telemetry.snapshot('b', 0);
    telemetry.snapshot('b', 1);
    now += 5000;
    telemetry.snapshot('b', 2);

    final report = telemetry.takeReport();

    expect(report.snapshotsReceived, 2);
    expect(report.snapshotIntervalMs, isEmpty);
  });

  test('keeps battles independent', () {
    telemetry.snapshot('a', 10);
    telemetry.snapshot('b', 1);
    now += 50;
    telemetry.snapshot('a', 11);
    telemetry.snapshot('b', 2);

    expect(telemetry.takeReport().snapshotsMissed, 0);
  });

  test('measures RTT from the echoed ping time', () {
    final sentAt = DateTime(2026, 1, 1, 12);

    telemetry.pingSent();
    telemetry.pongReceived(sentAt, now: sentAt.add(const Duration(milliseconds: 42)));

    final report = telemetry.takeReport();

    expect(report.pingsSent, 1);
    expect(report.pongsReceived, 1);
    expect(report.rttMs, [42]);
  });

  test('report covers the period and resets counters', () {
    telemetry.moveSent();
    telemetry.moveSent();
    telemetry.moveDropped();
    telemetry.connectionLost();
    now += 10000;

    final first = telemetry.takeReport();

    expect(first.periodMs, 10000);
    expect(first.movesSent, 2);
    expect(first.movesDropped, 1);
    expect(first.connectionsLost, 1);
    expect(first.platform, isNotEmpty);

    now += 3000;
    final second = telemetry.takeReport();

    expect(second.periodMs, 3000);
    expect(second.movesSent, 0);
    expect(second.connectionsLost, 0);
  });
}
