import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Счётчик до конца боя (TASK-121), ближайшие к победе и своё место в углу (TASK-184).
void main() {
  /// Предметов и доля пути к победе (0,5 и больше — «мечи» навсегда).
  List<BattleParticipant> ranked(Map<String, (int, double)> items, {String? out, String? upgrade}) =>
      BattleConverter.fromProto(
        battle_proto.BattleObject()
          ..participants.addAll([
            for (final MapEntry(:key, value: (count, progress)) in items.entries)
              battle_proto.BattleParticipant()
                ..profileId = key
                ..state = key == out
                    ? battle_proto.ParticipantState.PARTICIPANT_ELIMINATED
                    : battle_proto.ParticipantState.PARTICIPANT_ACTIVE
                ..canUpgrade = key == upgrade
                ..victoryProgress = progress
                ..swordRows.addAll([
                  battle_proto.BattleSwordRow()..count = count ~/ 2,
                  battle_proto.BattleSwordRow()..count = count - count ~/ 2,
                ]),
          ]),
      ).byVictory;

  final rows = ranked({'me': (31, 0.04), 'c': (42, 0.05), 'b': (380, 0.5), 'gone': (300, 0.9), 'a': (57, 0.57)}, out: 'gone', upgrade: 'b');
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
    for (final text in ['57', '2.', '380', '4.', '31']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('42'), findsNothing);
    expect(find.text('300'), findsNothing);
    // Скрещённые мечи — только у «мечей» навсегда.
    expect(find.byType(WeaponGlyph), findsOneWidget);
    expect(tester.getTopRight(find.byKey(const ValueKey('standingMe'))).dx, greaterThan(330));

    await show(tester, ranked({'me': (20, 0), 'b': (30, 0), 'c': (10, 0)}));
    expect(find.byKey(const ValueKey('standing0')), findsOneWidget);
    expect(find.byKey(const ValueKey('standingMe')), findsOneWidget);
    expect(find.text('10'), findsNothing);

    await show(tester, const []);
    expect(find.byKey(const ValueKey('standingMe')), findsNothing);
    expect(find.byKey(const ValueKey('standing0')), findsNothing);
  });

  test('порядок (TASK-187): сначала «мечи» навсегда, потом по числу; поровну — постоянный', () {
    List<String> ids(List<BattleParticipant> list) => [for (final p in list) p.profileId];

    expect(ids(ranked({'stones': (300, 0.4), 'few': (5, 0.507), 'none': (0, 0.5), 'many': (90, 0.62)})), ['many', 'few', 'none', 'stones']);
    // Шесть рядов камней ждут апгрейда — это ещё не «мечи».
    expect(ids(ranked({'ready': (378, 0.5), 'blade': (1, 0.501)}, upgrade: 'ready')), ['blade', 'ready']);
    expect(ids(ranked({'b': (3, 0), 'a': (3, 0), 'c': (3, 0)})), ['a', 'b', 'c']);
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
