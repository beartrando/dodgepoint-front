import 'dart:async';

import 'package:front/infrastructure/error/error_reporter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class SentryErrorReporter implements ErrorReporter {
  @override
  void fatal(Object error, StackTrace stack) {
    unawaited(
      Sentry.captureException(
        error,
        stackTrace: stack,
        withScope: (scope) => scope.level = SentryLevel.fatal,
      ),
    );
  }

  @override
  void report(Object error, StackTrace stack) {
    unawaited(
      Sentry.captureException(
        error,
        stackTrace: stack,
        withScope: (scope) => scope.level = SentryLevel.error,
      ),
    );
  }
}
