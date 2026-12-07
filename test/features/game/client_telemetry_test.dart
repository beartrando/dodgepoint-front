import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/telemetry/client_telemetry_probes.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/presentation/intent_sender.dart';

/// Телеметрия клиента: что видит игрок (DODGEPOINT-32).
void main() {
  group('NetworkTelemetry: рендер, сглаживание, контекст', () {
    late int now;
    late NetworkTelemetry telemetry;

    setUp(() {
      now = 0;
      telemetry = NetworkTelemetry(nowMs: () => now);
    });

    test('кадры: janky — дольше бюджета экрана, long — дольше 50 мс', () {
      telemetry.device(refreshRateHz: 120);
      telemetry.frame(buildMs: 2, rasterMs: 3, totalMs: 7); // в бюджете 8.3 мс
      telemetry.frame(buildMs: 5, rasterMs: 6, totalMs: 12); // janky
      telemetry.frame(buildMs: 30, rasterMs: 40, totalMs: 70); // janky и long

      final report = telemetry.takeReport();

      expect(report.frames, 3);
      expect(report.framesJanky, 2);
      expect(report.framesLong, 1);
      expect(report.refreshRateHz, 120);
      expect(report.frameBuildMs, [2, 5, 30]);
      expect(telemetry.takeReport().frames, 0);
    });

    test('поправки: свой участник отдельно, прыжки считаются', () {
      telemetry.correction(3, self: true, snapped: false);
      telemetry.correction(80, self: false, snapped: true);
      telemetry.extrapolation(250, clamped: true);
      telemetry.clockLateness(-12);
      telemetry.clockReset();

      final report = telemetry.takeReport();

      expect(report.correctionSelf, [3]);
      expect(report.correctionOthers, [80]);
      expect(report.correctionSnaps, 1);
      expect(report.extrapolationMs, [250]);
      expect(report.extrapolationClamped, 1);
      expect(report.clockLatenessMs, [-12]);
      expect(report.clockResets, 1);
    });

    test('фон: время учитывается, интервал между снимками через фон не попадает', () {
      telemetry.snapshot('b', 1);
      now = 50;
      telemetry.snapshot('b', 2);
      now = 100;
      telemetry.background();
      now = 700; // 600 мс в фоне — меньше предела паузы, но это не сетевой интервал
      telemetry.foreground();
      telemetry.snapshot('b', 3);

      final report = telemetry.takeReport();

      expect(report.backgroundMs, 600);
      expect(report.snapshotIntervalMs, [50]);
    });

    test('фон через границу отчёта делится между периодами', () {
      telemetry.background();
      now = 300;
      expect(telemetry.takeReport().backgroundMs, 300);
      now = 500;
      telemetry.foreground();
      expect(telemetry.takeReport().backgroundMs, 200);
    });

    test('битва и диапазон тиков периода; сеть и смены сети', () {
      telemetry.network('wifi');
      telemetry.snapshot('b', 10);
      telemetry.snapshot('b', 11);
      telemetry.battleSize(humans: 1, bots: 9);
      telemetry.network('cellular');

      final first = telemetry.takeReport();

      expect(first.battleId, 'b');
      expect([first.tickFrom, first.tickTo], [10, 11]);
      expect([first.battleHumans, first.battleBots], [1, 9]);
      expect(first.network, 'cellular');
      expect(first.networkChanges, 1);

      telemetry.snapshot('b', 12);
      final second = telemetry.takeReport();

      expect([second.tickFrom, second.tickTo], [12, 12]);
      expect(second.network, 'cellular');
      expect(second.networkChanges, 0);
    });

    test('тип сети по результатам connectivity_plus', () {
      expect(ClientTelemetryProbes.networkKind([ConnectivityResult.mobile]), 'cellular');
      expect(ClientTelemetryProbes.networkKind([ConnectivityResult.vpn, ConnectivityResult.wifi]), 'wifi');
      expect(ClientTelemetryProbes.networkKind([ConnectivityResult.none]), 'none');
      expect(ClientTelemetryProbes.networkKind([]), 'unknown');
    });
  });

  group('BattleView: наблюдатель сглаживания', () {
    final t0 = DateTime.utc(2026, 1, 1);
    DateTime at(double seconds) => t0.add(Duration(microseconds: (seconds * 1e6).round()));

    BattleParticipant participant(String id, double x) => BattleParticipant(
          profileId: id,
          state: ParticipantState.active,
          connected: true,
          position: Vec2(x, 0),
          velocity: const Vec2(100, 0),
          radius: 18,
          lives: 5,
          invulnerableUntil: null,
          targetId: null,
          aim: Vec2.zero,
        );

    BattleState snapshot(int tick, double receivedAt, {double meX = 0, double otherX = 500}) => BattleState(
          id: 'b',
          status: BattleStatus.started,
          mapWidth: 2000,
          mapHeight: 2000,
          participants: [participant('me', meX), participant('other', otherX)],
          projectiles: const [],
          pickups: const [],
          receivedAt: at(receivedAt),
          tick: tick,
          worldTimeMs: tick * 50,
        );

    late List<(double, bool, bool)> corrections;
    late List<(double, bool)> extrapolations;
    late List<double> lateness;
    late int resets;
    late BattleView view;

    setUp(() {
      corrections = [];
      extrapolations = [];
      lateness = [];
      resets = 0;
      view = BattleView(
        'me',
        telemetry: BattleViewTelemetry(
          correction: (d, {required self, required snapped}) => corrections.add((d, self, snapped)),
          extrapolation: (ms, {required clamped}) => extrapolations.add((ms, clamped)),
          clockLateness: lateness.add,
          clockReset: () => resets++,
        ),
      );
    });

    void show(double now) {
      for (final p in view.value!.participants) {
        view.extrapolate(p.position, p.velocity, at(now), key: p.profileId);
      }
    }

    test('поправка участника при новом снимке; большая — прыжок', () {
      view.value = snapshot(1, 0.1, meX: 5, otherX: 505);
      show(0.1);
      // Свой — на 3 ед правее ожидаемого, другой — на 100 ед (телепорт).
      view.value = snapshot(2, 0.15, meX: 13, otherX: 610);
      show(0.15);

      expect(corrections, hasLength(2));
      final self = corrections.firstWhere((c) => c.$2);
      final other = corrections.firstWhere((c) => !c.$2);

      expect(self.$1, closeTo(3, 1e-6));
      expect(self.$3, isFalse);
      expect(other.$1, closeTo(100, 1e-6));
      expect(other.$3, isTrue);
    });

    test('отрисовка своего участника: насколько ушла от снимка и упор в предел', () {
      view.value = snapshot(1, 0.1);
      view.extrapolate(Vec2.zero, Vec2.zero, at(0.12), key: 'me');
      view.extrapolate(Vec2.zero, Vec2.zero, at(2), key: 'me'); // снимки перестали приходить
      view.extrapolate(Vec2.zero, Vec2.zero, at(0.12), key: 'other'); // чужой — не считается

      expect(extrapolations, hasLength(2));
      expect(extrapolations[0].$1, closeTo(20, 1e-3));
      expect(extrapolations[0].$2, isFalse);
      expect(extrapolations[1].$1, closeTo(BattleView.maxExtrapolation * 1000, 1e-6));
      expect(extrapolations[1].$2, isTrue);
    });

    test('часы: опоздание снимка и сброс при большом расхождении (первый снимок — не сброс)', () {
      view.value = snapshot(1, 0.10);
      view.value = snapshot(2, 0.17); // ожидался в 0.15 — на 20 мс позже
      view.value = snapshot(3, 2.00); // пауза: расхождение больше порога — сброс

      expect(lateness.first, closeTo(20, 1e-3));
      expect(resets, 1);
    });
  });

  group('Задержка ввода', () {
    test('касание → пакет: отмечается начало ввода, повтор без нового ввода не считается', () async {
      final controls = GameControls();
      final latencies = <int>[];
      final sender = IntentSender(
        controls: controls,
        canSend: () => true,
        send: (_) => 1,
        acknowledgedSeq: () => 0,
        onInputLatency: latencies.add,
      );

      controls.leftStick = const Vec2(1, 0);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      sender.flush();
      sender.flush(); // ввод тот же — не новое касание
      controls.leftStick = const Vec2(0, 1); // смена направления без покоя — не новое касание
      sender.flush();

      expect(latencies, hasLength(1));
      expect(latencies.single, greaterThanOrEqualTo(15));

      controls.leftStick = Vec2.zero;
      sender.flush(); // сигнал остановки — не ввод
      controls.rightStick = const Vec2(0, -1); // правый стик после покоя — новое касание
      sender.flush();

      expect(latencies, hasLength(2));
    });

    test('пакет не ушёл (нет соединения) — задержка не считается', () {
      final controls = GameControls();
      final latencies = <int>[];
      final sender = IntentSender(
        controls: controls,
        canSend: () => true,
        send: (_) => 0,
        acknowledgedSeq: () => 0,
        onInputLatency: latencies.add,
      );

      controls.leftStick = const Vec2(1, 0);
      sender.flush();

      expect(latencies, isEmpty);
    });
  });
}
