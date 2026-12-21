import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/features/setting/ui/settings_screen.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройка «Горизонтальный экран» (TASK-117).
void main() {
  test('настройки, сохранённые до TASK-117, — экран вертикальный', () async {
    SharedPreferences.setMockInitialValues({
      'setting': '{"soundEnabled":true,"effectsSoundEnabled":true,"vibrationEnabled":true,"crashReportsEnabled":true}',
    });

    expect((await SettingStorage(await SharedPreferences.getInstance()).load()).landscapeEnabled.value, isFalse);
  });

  testWidgets('переключатель сразу поворачивает экран и запоминает выбор', (tester) async {
    final applied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') applied.add(call.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage = SettingStorage(preferences);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          settingDomainProvider.overrideWithValue(SettingDomain(await storage.load())),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Горизонтальный экран'));
    await tester.pumpAndSettle();
    expect((await storage.load()).landscapeEnabled.value, isTrue);

    await tester.tap(find.text('Горизонтальный экран'));
    await tester.pumpAndSettle();
    expect((await storage.load()).landscapeEnabled.value, isFalse);

    expect(applied, [
      ['DeviceOrientation.landscapeLeft', 'DeviceOrientation.landscapeRight'],
      ['DeviceOrientation.portraitUp'],
    ]);
  });
}
