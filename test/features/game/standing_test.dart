import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Счётчик до конца боя (TASK-121), своё место и лидер в углу (TASK-122).
void main() {
  const rows = [
    BattleRatingRow(profileId: 'a', hitsDealt: 30),
    BattleRatingRow(profileId: 'b', hitsDealt: 20),
    BattleRatingRow(profileId: 'me', hitsDealt: 10),
  ];
  final profiles = ParticipantProfiles()
    ..set('a', avatar: ProfileAvatar.none(), nickname: 'Очень длинное имя лидера арены')
    ..set('me', avatar: ProfileAvatar.none(), nickname: 'Я');

  Future<void> show(WidgetTester tester, List<BattleRatingRow> rows, {int timeLeft = 0, Locale locale = const Locale('ru')}) async {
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
            timeLeft: timeLeft,
            standing: Standing(rows: rows, myId: 'me', profiles: profiles),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('лидер и своё место; сам лидер — одна строка; рейтинга нет — пусто', (tester) async {
    await show(tester, rows);
    expect(find.text('Очень длинное имя лидера арены'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('3.'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('20'), findsNothing);
    expect(tester.getTopRight(find.byKey(const ValueKey('standingMe'))).dx, greaterThan(330));

    await show(tester, const [BattleRatingRow(profileId: 'me', hitsDealt: 5), BattleRatingRow(profileId: 'b')]);
    expect(find.byKey(const ValueKey('standingMe')), findsOneWidget);
    expect(find.byKey(const ValueKey('standingLeader')), findsNothing);

    await show(tester, const []);
    expect(find.byKey(const ValueKey('standingLeader')), findsNothing);
    expect(find.byKey(const ValueKey('standingMe')), findsNothing);
  });

  testWidgets('счётчик — минуты и секунды; бой без ограничения — счётчика нет', (tester) async {
    await show(tester, rows, timeLeft: 845);
    expect(find.text('14:05'), findsOneWidget);
    await show(tester, rows, timeLeft: 9);
    expect(find.text('0:09'), findsOneWidget);
    await show(tester, rows);
    expect(find.byKey(const ValueKey('timeLeft')), findsNothing);
  });

  testWidgets('верхняя строка помещается на узком телефоне на всех языках', (tester) async {
    for (final locale in S.delegate.supportedLocales) {
      await show(tester, rows, timeLeft: 900, locale: locale);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
}
