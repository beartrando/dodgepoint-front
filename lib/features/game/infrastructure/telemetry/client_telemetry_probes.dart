import 'dart:async';
import 'dart:io' show Platform;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:front/features/game/infrastructure/telemetry/network_telemetry.dart';

/// Источники телеметрии игрового экрана (DODGEPOINT-32): кадры Flutter, тип
/// сети, устройство и уход приложения в фон. Живут, пока открыт экран битвы.
class ClientTelemetryProbes {
  final NetworkTelemetry telemetry;
  final Connectivity _connectivity;
  final DeviceInfoPlugin _deviceInfo;

  StreamSubscription<List<ConnectivityResult>>? _network;
  AppLifecycleListener? _lifecycle;
  bool _timings = false;

  ClientTelemetryProbes(this.telemetry, {Connectivity? connectivity, DeviceInfoPlugin? deviceInfo})
      : _connectivity = connectivity ?? Connectivity(),
        _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  void start() {
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _timings = true;

    _lifecycle = AppLifecycleListener(onStateChange: onLifecycle);

    telemetry.device(cpuCores: kIsWeb ? 0 : Platform.numberOfProcessors, refreshRateHz: _refreshRate());
    unawaited(_detectDevice());
    unawaited(_watchNetwork());
  }

  void dispose() {
    if (_timings) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _timings = false;
    }
    _lifecycle?.dispose();
    _lifecycle = null;
    _network?.cancel();
    _network = null;
  }

  @visibleForTesting
  void onLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      telemetry.foreground();
    } else if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      telemetry.background();
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      telemetry.frame(
        buildMs: timing.buildDuration.inMicroseconds / 1000,
        rasterMs: timing.rasterDuration.inMicroseconds / 1000,
        totalMs: timing.totalSpan.inMicroseconds / 1000,
      );
    }
  }

  Future<void> _watchNetwork() async {
    try {
      telemetry.network(networkKind(await _connectivity.checkConnectivity()));
      _network = _connectivity.onConnectivityChanged.listen((results) => telemetry.network(networkKind(results)));
    } catch (_) {
      // Плагина нет (тесты, неподдерживаемая платформа) — сеть остаётся unknown.
    }
  }

  Future<void> _detectDevice() async {
    try {
      final String model;
      if (kIsWeb) {
        model = (await _deviceInfo.webBrowserInfo).browserName.name;
      } else if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        model = '${info.manufacturer} ${info.model}';
      } else if (Platform.isIOS) {
        model = (await _deviceInfo.iosInfo).utsname.machine;
      } else {
        model = Platform.operatingSystem;
      }
      telemetry.device(model: model);
    } catch (_) {
      // Модель не определилась — отчёт уйдёт без неё.
    }
  }

  static double? _refreshRate() {
    try {
      final views = WidgetsBinding.instance.platformDispatcher.views;
      return views.isEmpty ? null : views.first.display.refreshRate;
    } catch (_) {
      return null;
    }
  }

  /// Тип сети по результатам connectivity_plus: при нескольких — самый «быстрый».
  static String networkKind(List<ConnectivityResult> results) {
    const priority = [
      (ConnectivityResult.wifi, 'wifi'),
      (ConnectivityResult.ethernet, 'ethernet'),
      (ConnectivityResult.mobile, 'cellular'),
      (ConnectivityResult.vpn, 'vpn'),
      (ConnectivityResult.bluetooth, 'other'),
      (ConnectivityResult.other, 'other'),
      (ConnectivityResult.none, 'none'),
    ];

    for (final (result, kind) in priority) {
      if (results.contains(result)) return kind;
    }

    return 'unknown';
  }
}
