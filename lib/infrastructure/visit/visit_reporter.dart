import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:front/app_game.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';

/// Раз в день (UTC) сообщает серверу, что приложение открыли (TASK-268): по этим дням видно,
/// возвращаются ли игроки. Не дошло — повторит, когда приложение снова откроют.
class VisitReporter {
  static const _device = MethodChannel('dodgepoint/device');

  final AuthorizedHttpClient _http;
  final AppGame game;
  final DateTime Function() _now;
  String? _reported;

  VisitReporter(this._http, {this.game = appGame, DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Сообщить сейчас и при каждом возвращении в приложение.
  AppLifecycleListener start() {
    report();
    return AppLifecycleListener(onResume: report);
  }

  Future<void> report() async {
    final day = _now().toUtc().toIso8601String().substring(0, 10);
    if (_reported == day) return;
    _reported = day;

    try {
      final robot = await _isRobot();
      final response = await _http.post('/battle/visit', body: {'game': game.wire, if (robot) 'robot': true});
      if (response.statusCode >= 400) throw Exception('status ${response.statusCode}');
    } catch (error) {
      _reported = null;
      debugPrint('Visit is not reported: $error');
    }
  }

  /// Сборку запустил робот Google Play.
  static Future<bool> _isRobot() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      return await _device.invokeMethod<bool>('isTestLab') ?? false;
    } catch (_) {
      return false;
    }
  }
}
