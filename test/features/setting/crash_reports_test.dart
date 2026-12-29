import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/features/setting/ui/settings_screen.dart';
import 'package:front/infrastructure/error/crash_reports.dart';
import 'package:front/infrastructure/error/error_reporter.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Reporter implements ErrorReporter {
  final sent = <Object>[];
  @override
  void fatal(Object error, StackTrace stack) => sent.add(error);
  @override
  void report(Object error, StackTrace stack) => sent.add(error);
}

/// Настройка отправки отчётов о сбоях (TASK-94).
void main() {
  late _Reporter reporter;
  late List<String> calls;
  late CrashReports reports;

  // Создаётся в теле теста: очередь переключений должна жить в зоне testWidgets.
  void create() {
    reporter = _Reporter();
    calls = [];
    reports = CrashReports(
      start: () async {
        calls.add('start');
        return reporter;
      },
      stop: () async => calls.add('stop'),
    );
  }

  test('выключено с запуска — отправка не запускается, ошибки не уходят', () async {
    create();
    await reports.setEnabled(false);
    reports.fatal('e', StackTrace.empty);

    expect(calls, isEmpty);
    expect(reporter.sent, isEmpty);
  });

  test('выключение останавливает, включение возобновляет', () async {
    create();
    await reports.setEnabled(true);
    reports.fatal('1', StackTrace.empty);
    await reports.setEnabled(false);
    reports.fatal('2', StackTrace.empty);
    await reports.setEnabled(true);
    reports.fatal('3', StackTrace.empty);

    expect(calls, ['start', 'stop', 'start']);
    expect(reporter.sent, ['1', '3']);
  });

  test('быстрые переключения — итог по последнему', () async {
    create();
    reports.setEnabled(true);
    await reports.setEnabled(false);

    expect(calls, ['start', 'stop']);
  });

  test('настройки, сохранённые до TASK-94, — отчёты включены', () async {
    SharedPreferences.setMockInitialValues({
      'setting': '{"soundEnabled":false,"effectsSoundEnabled":true,"vibrationEnabled":true}',
    });
    final setting = await SettingStorage(await SharedPreferences.getInstance()).load();

    expect(setting.crashReportsEnabled.value, isTrue);
    expect(setting.musicMode, MusicMode.silence);
  });

  testWidgets('переключатель сохраняет выбор и останавливает отправку', (tester) async {
    create();
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage = SettingStorage(preferences);
    await reports.setEnabled(true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          settingDomainProvider.overrideWithValue(SettingDomain(await storage.load())),
          crashReportsProvider.overrideWithValue(reports),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Отправлять отчёты о сбоях'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('crashReports')));
    await tester.pumpAndSettle();

    expect(calls, ['start', 'stop']);
    expect((await storage.load()).crashReportsEnabled.value, isFalse);
  });
}
