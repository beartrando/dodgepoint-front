import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/error/error_reporter.dart';

/// Отчёты о сбоях: включаются и выключаются настройкой игрока (TASK-94).
///
/// Выключено — Sentry не запущен вовсе, а не отбрасывает события фильтром: сбои
/// нативной части он отправляет в обход Dart, фильтр их не увидел бы.
class CrashReports {
  /// Запустить отправку; null — не настроена (нет DSN) или не запустилась.
  final Future<ErrorReporter?> Function() _start;
  final Future<void> Function() _stop;

  ErrorReporter? _reporter;
  Future<void> _last = Future.value();

  CrashReports({required Future<ErrorReporter?> Function() start, required Future<void> Function() stop})
    : _start = start,
      _stop = stop;

  /// Переключения идут по очереди: итог — последнее из них.
  Future<void> setEnabled(bool enabled) => _last = _last.then((_) async {
    if (enabled == (_reporter != null)) return;

    if (enabled) {
      _reporter = await _start();
    } else {
      _reporter = null;
      await _stop();
    }
  });

  void fatal(Object error, StackTrace stack) => _reporter?.fatal(error, stack);
}

/// Нет (тесты) — отчёты не отправляются.
final crashReportsProvider = Provider<CrashReports?>((ref) => null);
