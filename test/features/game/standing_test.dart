import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Счётчик до конца боя (TASK-121), ближайшие к победе и своё место в углу (TASK-184).
void main() {
  List<BattleParticipant> ranked(Map<String, double> progress, {String? out}) => BattleConverter.fromProto(
    battle_proto.BattleObject()
      ..participants.addAll([
        for (final MapEntry(:key, :value) in progress.entries)
          battle_proto.BattleParticipant()
            ..profileId = key
            ..state = key == out
                ? battle_proto.ParticipantState.PARTICIPANT_ELIMINATED
                : battle_proto.ParticipantState.PARTICIPANT_ACTIVE
            ..victoryProgress = value,
      ]),
  ).byVictory;

  final rows = ranked({'me': 0.1, 'c': 0.2, 'b': 0.5, 'gone': 0.9, 'a': 0.639}, out: 'gone');
  final profiles = ParticipantProfiles()
    ..set('a', avatar: ProfileAvatar.none(), nickname: 'Очень длинное имя лидера арены')
    ..set('me', avatar: ProfileAvatar.none(), nickname: 'Я');

  Future<void> show(WidgetTester tester, List<BattleParticipant> rows, {Locale locale = const Locale('ru')}) async {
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
            standing: Standing(ranked: rows, myId: 'me', profiles: profiles),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('первые двое и своё место; сам в двойке — две строки; выбывших нет; пусто — ничего', (tester) async {
    await show(tester, rows);
    expect(find.text('Очень длинное имя лидера арены'), findsOneWidget);
    for (final text in ['63%', '2.', '50%', '4.', '10%']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('20%'), findsNothing);
    expect(find.text('90%'), findsNothing);
    expect(tester.getTopRight(find.byKey(const ValueKey('standingMe'))).dx, greaterThan(330));

    await show(tester, ranked({'me': 0.4, 'b': 0.6, 'c': 0.1}));
    expect(find.byKey(const ValueKey('standing0')), findsOneWidget);
    expect(find.byKey(const ValueKey('standingMe')), findsOneWidget);
    expect(find.text('10%'), findsNothing);

    await show(tester, const []);
    expect(find.byKey(const ValueKey('standingMe')), findsNothing);
    expect(find.byKey(const ValueKey('standing0')), findsNothing);
  });

  test('поровну — порядок постоянный; 100 % — только победа', () {
    expect(ranked({'b': 0, 'a': 0, 'c': 0}).map((p) => p.profileId), ['a', 'b', 'c']);
    expect([0.0, 0.25, 0.5, 0.9999, 1.0].map(Standing.percent), ['0%', '25%', '50%', '99%', '100%']);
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
