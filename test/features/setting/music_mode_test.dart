import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/features/setting/ui/settings_screen.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Настройка «Музыка» (TASK-279).
void main() {
  Future<SettingStorage> open(WidgetTester tester) async {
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
    return storage;
  }

  test('прежний выключатель звука: выключен — тишина, включён — статичная', () async {
    for (final (sound, mode) in [(false, MusicMode.silence), (true, MusicMode.static)]) {
      SharedPreferences.setMockInitialValues({
        'setting': '{"soundEnabled":$sound,"effectsSoundEnabled":true,"vibrationEnabled":true}',
      });
      expect((await SettingStorage(await SharedPreferences.getInstance()).load()).musicMode, mode);
    }
  });

  testWidgets('выбирается из трёх и запоминается', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await open(tester);
    expect(find.text('Статичная'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('musicMode')));
    await tester.pumpAndSettle();
    expect(find.text('Тишина'), findsOneWidget);
    await tester.tap(find.text('Адаптивная').last);
    await tester.pumpAndSettle();
    expect((await storage.load()).musicMode, MusicMode.adaptive);
  });

  testWidgets('где адаптивной нет, её нет и в списке', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    SharedPreferences.setMockInitialValues({
      'setting': '{"musicMode":"adaptive","effectsSoundEnabled":true,"vibrationEnabled":true}',
    });
    await open(tester);
    expect(find.text('Статичная'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('musicMode')));
    await tester.pumpAndSettle();
    expect(find.text('Адаптивная'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
