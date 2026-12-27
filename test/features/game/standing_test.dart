import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Счётчик до конца боя (TASK-121), ближайшие к победе и своё место в углу (TASK-184).
void main() {
  /// Строки по местам, как их прислал сервер: предметов и «мечи» ли навсегда.
  List<BattleRatingRow> ranked(Map<String, (int, bool)> items, {String? out}) => [
    for (final MapEntry(:key, value: (count, blades)) in items.entries)
      BattleRatingRow(profileId: key, items: count, blades: blades, out: key == out),
  ];

  final rows = ranked({'gone': (300, true), 'a': (57, true), 'b': (380, false), 'c': (42, false), 'me': (31, false)}, out: 'gone');
  final profiles = ParticipantProfiles()
    ..set('a', avatar: ProfileAvatar.none(), nickname: 'Очень длинное имя лидера арены')
    ..set('me', avatar: ProfileAvatar.none(), nickname: 'Я');

  Future<void> show(WidgetTester tester, List<BattleRatingRow> rows, {Locale locale = const Locale('ru')}) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(
          body: GameHud(
            players: 20,
            lives: 100,
            onBack: () {},
            onRating: () {},
            standing: Standing(rows: rows, myId: 'me', profiles: profiles),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('первые двое и своё место; сам в двойке — две строки; выбывших нет; пусто — ничего', (tester) async {
    await show(tester, rows);
    expect(find.text('Очень длинное имя лидера арены'), findsOneWidget);
    for (final text in ['57', '2.', '380', '4.', '31']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('42'), findsNothing);
    expect(find.text('300'), findsNothing);
    // Скрещённые мечи — только у «мечей» навсегда.
    expect(find.byType(WeaponGlyph), findsOneWidget);
    expect(tester.getTopRight(find.byKey(const ValueKey('standingMe'))).dx, greaterThan(330));

    await show(tester, ranked({'b': (30, false), 'me': (20, false), 'c': (10, false)}));
    expect(find.byKey(const ValueKey('standing0')), findsOneWidget);
    expect(find.byKey(const ValueKey('standingMe')), findsOneWidget);
    expect(find.text('10'), findsNothing);

    await show(tester, const []);
    expect(find.byKey(const ValueKey('standingMe')), findsNothing);
    expect(find.byKey(const ValueKey('standing0')), findsNothing);
  });

  testWidgets('верхняя строка помещается на узком телефоне на всех языках', (tester) async {
    for (final locale in S.delegate.supportedLocales) {
      await show(tester, rows, locale: locale);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  test('жизни: целым числом, вверх (TASK-159)', () {
    expect(GameHud.livesText(5), '5');
    expect(GameHud.livesText(9 + 2 / 3), '10');
    expect(GameHud.livesText(9.2), '10');
    expect(GameHud.livesText(1 - 1 / 3 - 1 / 3 - 1 / 3 + 1), '1');
    expect(GameHud.livesText(0.04), '1');
    expect(GameHud.livesText(0), '0');
  });
}
