import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/domain/setting/value_objects/setting.dart';
import 'package:front/features/game/presentation/spectator_mode.dart';
import 'package:front/features/game/ui/widgets/spectator_bar.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Тени и музыка у зрителя (TASK-288), «чистый экран» (TASK-296).
void main() {
  testWidgets('кнопки: тени — только в ближнем бою, музыка меняется сразу, «чистый экран» оставляет только имя', (tester) async {
    if (Platform.environment['SHOTS'] != null) {
      final root = '${Platform.environment['HOME']}/flutter/bin/cache/artifacts/material_fonts';
      for (final (name, file) in [('Roboto', 'Roboto-Regular.ttf'), ('MaterialIcons', 'MaterialIcons-Regular.otf')]) {
        await tester.runAsync(() => (FontLoader(name)..addFont(File('$root/$file').readAsBytes().then((b) => b.buffer.asByteData()))).load());
      }
    }
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      settingDomainProvider.overrideWithValue(SettingDomain(const Setting.defaultValue())),
    ]);
    addTearDown(container.dispose);
    final key = GlobalKey();
    var cleaned = 0;
    Future<void> show({required bool melee, bool clean = false}) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ru'),
          theme: ThemeData.dark(),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(body: SpectatorBar(name: 'Командос', onPrevious: () {}, onNext: () {}, hasShadows: melee, clean: clean, onClean: () => cleaned++)),
          ),
        ),
      ),
    );

    await show(melee: false);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('watchShadows')), findsNothing);

    await show(melee: true);
    await tester.pumpAndSettle();
    final mode = container.read(spectatorModeProvider);
    expect(mode.shadows, isFalse);
    await tester.tap(find.byKey(const ValueKey('watchShadows')));
    await tester.pumpAndSettle();
    expect(mode.shadows, isTrue);

    await tester.tap(find.byKey(const ValueKey('watchMusic')));
    await tester.pumpAndSettle();
    if (Platform.environment['SHOTS'] case final dir?) {
      await tester.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        File('$dir/spectator_bar.png').writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      });
    }
    await tester.tap(find.text('Адаптивная'));
    await tester.pumpAndSettle();
    expect(container.read(settingProvider).musicMode, MusicMode.adaptive);

    await tester.tap(find.byTooltip('Чистый экран'));
    expect(cleaned, 1);
    await show(melee: true, clean: true);
    await tester.pumpAndSettle();
    expect(find.text('Командос'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });
}
