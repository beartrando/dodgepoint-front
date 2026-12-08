import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/app.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/features/update/infrastructure/app_update_service.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/error/error_reporter.dart';
import 'package:front/infrastructure/error/sentry_error_reporter.dart';
import 'package:logger/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

final logger = Logger();
ErrorReporter? _errorReporter;

/// Версия сборки из `--dart-define=APP_VERSION` (задаёт CI).
const _appVersion = String.fromEnvironment('APP_VERSION');

/// Коммит из `--dart-define=GIT_SHA` (задаёт CI).
const _gitSha = String.fromEnvironment('GIT_SHA');

Future<void> main() async {
  // Sentry подключается к этим же обработчикам цепочкой (FlutterErrorIntegration
  // и OnErrorIntegration), поэтому capture выполняет Sentry, а здесь идёт
  // только логирование.
  FlutterError.onError = _handleFlutterError;
  PlatformDispatcher.instance.onError = _handlePlatformError;

  runZonedGuarded(() async {
    await _bootstrapFlutter();
    await _initSentry();

    final container = await _initRiverpodContainer();

    runApp(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );

    await AppUpdateService(logger).checkAndUpdate();
  }, _handleZoneError);
}

void _handleFlutterError(FlutterErrorDetails details) {
  FlutterError.dumpErrorToConsole(details);
  debugPrint('Flutter error: ${details.exceptionAsString()}\n${details.stack}');
  logger.e(
    'Flutter error',
    error: details.exception,
    stackTrace: details.stack,
  );
}

bool _handlePlatformError(Object error, StackTrace stack) {
  debugPrint('Uncaught platform error: $error\n$stack');
  logger.e('Uncaught platform error', error: error, stackTrace: stack);
  return true;
}

/// Ошибки вне обработчиков выше (например, из runZonedGuarded).
void _handleZoneError(Object error, StackTrace stack) {
  debugPrint('Uncaught async error: $error\n$stack');
  logger.e('Async error', error: error, stackTrace: stack);
  _errorReporter?.fatal(error, stack);
}

Future<void> _bootstrapFlutter() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await dotenv.load(fileName: '.env');
}

/// Инициализация Sentry. DSN и environment приходят из `.env`
/// (`SENTRY_DSN`, `SENTRY_ENVIRONMENT`), поэтому одна конфигурация на все
/// среды: dev, uat, prod.
Future<void> _initSentry() async {
  final dsn = dotenv.env['SENTRY_DSN']?.trim();
  if (dsn == null || dsn.isEmpty) {
    logger.w('SENTRY_DSN is not set — Sentry is disabled');
    return;
  }

  try {
    await SentryFlutter.init((options) {
      options.dsn = dsn;
      options.environment = dotenv.env['SENTRY_ENVIRONMENT']?.trim();
      options.release = _releaseName();
    });
    _errorReporter = SentryErrorReporter();
  } catch (error, stack) {
    // Sentry не должно мешать запуску приложения.
    logger.w('Sentry initialization failed', error: error, stackTrace: stack);
  }
}

/// `front@<версия>+<коммит>` — так события склеиваются по релизу в Sentry.
String _releaseName() {
  final version = _appVersion.isEmpty ? '0.0.0' : _appVersion;
  return _gitSha.isEmpty ? 'front@$version' : 'front@$version+$_gitSha';
}

Future<ProviderContainer> _initRiverpodContainer() async {
  final preferences = await SharedPreferences.getInstance();

  final settingStorage = SettingStorage(preferences);
  final setting = await settingStorage.load();
  final settingDomain = SettingDomain(setting);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),

      settingDomainProvider.overrideWithValue(settingDomain),
    ],
  );

  try {
    final authService = container.read(authServiceProvider);
    await authService.getOrCreateAccessToken();
  } catch (error, stack) {
    logger.w('Initial access token acquisition failed', error: error, stackTrace: stack);
  }

  // final authService = container.read(authServiceProvider);
  // await authService.getOrCreateJwt();

  return container;
}
