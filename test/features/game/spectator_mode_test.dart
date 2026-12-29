import 'dart:io';
import 'dart:math' as math;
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
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/spectator_mode.dart';
import 'package:front/features/game/presentation/watched_player.dart';
import 'package:front/features/game/ui/widgets/spectator_bar.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

BattleParticipant _fighter(String id, {bool active = true}) => BattleParticipant(
  profileId: id, state: active ? ParticipantState.active : ParticipantState.eliminated, connected: true, position: Vec2.zero, velocity: Vec2.zero,
  radius: 18, lives: 3, invulnerableUntil: null, targetId: null, aim: Vec2.zero,
);

/// Режиссёр, тени и музыка у зрителя (TASK-288).
void main() {
  final start = DateTime(2026);
  final five = [for (final id in ['a', 'b', 'c', 'd', 'e']) _fighter(id)];

  test('половину времени — лидер, остальное — случайные; план от 10 до 20 с', () {
    final auto = AutoWatch(math.Random(3));
    final seconds = <String, int>{};
    final cuts = <int>[];
    var shown = 'a';
    for (var t = 0; t < 40000; t++) {
      final next = auto.pick(five, shown, 'b', start.add(Duration(seconds: t)));
      if (next != null) {
        shown = next;
        cuts.add(t);
      }
      seconds[shown] = (seconds[shown] ?? 0) + 1;
    }
    expect(seconds['b']! / 40000, closeTo(AutoWatch.leaderShare, 0.05));
    for (final id in ['a', 'c', 'd', 'e']) {
      expect(seconds[id]! / 40000, closeTo(0.125, 0.04));
    }
    final plans = [for (var i = 1; i < cuts.length; i++) cuts[i] - cuts[i - 1]];
    // Проверка раз в секунду: план видно с точностью до неё.
    expect(plans.reduce(math.min), inInclusiveRange(10, 11));
    expect(plans.reduce(math.max), inInclusiveRange(19, 20));
  });

  test('лидер неизвестен или выбыл — случайные; один на арене — он', () {
    final auto = AutoWatch(math.Random(1));
    for (var t = 0; t < 50; t++) {
      expect(auto.pick([_fighter('a'), _fighter('b', active: false), _fighter('c')], 'a', 'b', start.add(Duration(minutes: t))), 'c');
    }
    expect(auto.pick([_fighter('a')], 'a', null, start.add(const Duration(hours: 2))), 'a');
    expect(auto.pick(const [], 'a', null, start.add(const Duration(hours: 3))), isNull);
  });

  test('выбранного можно листать дальше; выбывшего не выбрать', () {
    final watched = WatchedPlayer()..update([_fighter('a'), _fighter('b', active: false), _fighter('c'), _fighter('d')], start);
    expect([watched.choose('c'), watched.choose('b'), watched.next()], ['c', 'c', 'd']);
  });

  testWidgets('кнопки: режиссёр, тени — только в ближнем бою, музыка меняется сразу', (tester) async {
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
    Future<void> show({required bool melee}) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ru'),
          theme: ThemeData.dark(),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(body: SpectatorBar(name: 'Командос', onPrevious: () {}, onNext: () {}, hasShadows: melee)),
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
    expect([mode.auto, mode.shadows], [false, false]);
    await tester.tap(find.byKey(const ValueKey('watchAuto')));
    await tester.tap(find.byKey(const ValueKey('watchShadows')));
    await tester.pumpAndSettle();
    expect([mode.auto, mode.shadows], [true, true]);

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
  });
}
