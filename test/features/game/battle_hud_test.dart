import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/ui/widgets/effects_bar.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/kill_feed.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/features/game/ui/widgets/strength_badge.dart';
import 'package:front/features/game/ui/widgets/teams_board.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Расположение на экране боя (TASK-295) и строки «кто кого убил» (TASK-310).
void main() {
  final later = DateTime.now().add(const Duration(minutes: 1));
  final profiles = ParticipantProfiles();
  for (final (id, name) in [('me', 'Я'), ('a', 'Очень длинное имя бойца'), ('b', 'Вася'), ('c', 'Командос Командосович')]) {
    profiles.set(id, avatar: ProfileAvatar.none(), nickname: name);
  }

  BattleParticipant fighter(String id, int team) => BattleParticipant(
    profileId: id, state: ParticipantState.active, connected: true, position: Vec2.zero, velocity: Vec2.zero, radius: 18, lives: 3,
    invulnerableUntil: null, targetId: null, aim: Vec2.zero, power: 776, team: team, primary: const BattleWeapon(WeaponPattern.single),
    effects: [for (final kind in [BonusKind.speed, BonusKind.shield, BonusKind.magnet, BonusKind.fireRate]) BattleEffect(kind: kind, rarity: Rarity.rare, until: later)],
  );

  BattleState battle({required bool teams, bool melee = false}) => BattleState(
    id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 400, projectiles: const [], pickups: const [], receivedAt: DateTime.now(),
    viewAngle: melee ? 90 : 0, remainingMs: 899000,
    participants: [for (final (i, id) in ['me', 'a', 'b', 'c'].indexed) fighter(id, teams ? i % 2 + 1 : 0)],
    bases: [if (teams) for (final team in [1, 2]) BattleBase(team: team, center: Vec2.zero, radius: 100, health: 2000, maxHealth: 3000, power: 300)],
    kills: const [
      BattleKill(id: 1, killerId: 'a', victimId: 'c', weapon: KillWeapon.gun),
      BattleKill(id: 2, killerId: 'me', victimId: 'a', weapon: KillWeapon.knife),
      BattleKill(id: 3, killerId: 'c', victimId: 'me', weapon: KillWeapon.swords),
      BattleKill(id: 4, killerId: 'b', victimId: 'gone-and-forgotten', weapon: KillWeapon.knife),
    ],
  );

  Future<void> show(WidgetTester tester, Size size, BattleState state, {bool clean = false}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final view = BattleView('me')..value = state;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: RepaintBoundary(
          child: Scaffold(
            backgroundColor: const Color(0xFF223344),
            body: GameHud(
              lives: 3,
              remainingMs: state.remainingMs,
              onBack: clean ? null : () {},
              onRating: clean ? null : () {},
              strength: StrengthBadge(battle: state, fighter: state.participant('me')),
              teams: state.hasBases ? TeamsBoard(bases: state.bases, myTeam: 1) : null,
              effects: EffectsBar(effects: state.participant('me')!.effects, now: DateTime.now()),
              kills: KillFeed(battle: state, view: view, profiles: profiles),
              standing: state.hasBases
                  ? null
                  : Standing(
                      myId: 'me',
                      profiles: profiles,
                      rows: const [
                        BattleRatingRow(profileId: 'a', items: 57, blades: true, hitsDealt: 0, hitsTaken: 0, eliminations: 0),
                        BattleRatingRow(profileId: 'b', items: 40, blades: false, hitsDealt: 0, hitsTaken: 0, eliminations: 0),
                        BattleRatingRow(profileId: 'me', items: 3, blades: false, hitsDealt: 0, hitsTaken: 0, eliminations: 0),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(360, 740), Size(640, 320), Size(1280, 720)]) {
    for (final teams in [false, true]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}, базы: $teams — всё на своих местах, ничего не перекрывается', (tester) async {
        if (Platform.environment['SHOTS'] != null) {
          final root = Platform.environment['FONTS'];
          for (final (name, file) in [('Roboto', 'Roboto-Regular.ttf'), ('MaterialIcons', 'MaterialIcons-Regular.otf')]) {
            await tester.runAsync(() => (FontLoader(name)..addFont(File('$root/$file').readAsBytes().then((b) => b.buffer.asByteData()))).load());
          }
        }
        await show(tester, size, battle(teams: teams, melee: !teams));
        expect(tester.takeException(), isNull);
        if (Platform.environment['SHOTS'] case final dir?) {
          await tester.runAsync(() async {
            final image = await tester.firstRenderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary)).toImage();
            File('$dir/hud-${size.width.toInt()}-$teams.png').writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          });
        }

        Rect at(Finder finder) => tester.getRect(finder);
        final back = at(find.byIcon(Icons.arrow_back));
        final clock = at(find.byKey(const ValueKey('battleClock')));
        final strength = at(find.byType(StrengthBadge));
        final rating = at(find.byKey(const ValueKey('ratingButton')));
        final effects = at(find.byKey(const ValueKey('effect-speed')));
        final kills = [for (var i = 1; i <= 4; i++) at(find.byKey(ValueKey('kill$i')))];
        final side = teams ? at(find.byType(TeamsBoard)) : at(find.byKey(const ValueKey('standing0')));

        expect((clock.left + strength.right) / 2, closeTo(size.width / 2, 20));
        expect(back.right, lessThanOrEqualTo(clock.left));
        expect(strength.right, lessThanOrEqualTo(rating.left));
        expect(effects.top, greaterThanOrEqualTo(back.bottom));
        expect(side.top, greaterThanOrEqualTo(rating.top + 24));
        if (teams) {
          expect(side.center.dx, closeTo(size.width / 2, 20));
        } else {
          expect(kills.first.top, greaterThan(at(find.byKey(const ValueKey('standingMe'))).bottom));
        }
        final boxes = [back, clock, strength, rating, for (final name in ['speed', 'shield', 'magnet', 'fireRate']) at(find.byKey(ValueKey('effect-$name'))), side, ...kills];
        for (final (i, a) in boxes.indexed) {
          expect(Offset.zero & size, predicate<Rect>((s) => s.expandToInclude(a) == s, 'вмещает $a'));
          for (final b in boxes.skip(i + 1)) {
            expect(a.deflate(0.5).overlaps(b), isFalse, reason: '$a и $b');
          }
        }
      });
    }
  }

  testWidgets('строки: своё имя выделено, имена — цвета команды; «чистый экран» — без кнопок', (tester) async {
    TextStyle style(int kill, String name) =>
        tester.widget<Text>(find.descendant(of: find.byKey(ValueKey('kill$kill')), matching: find.text(name))).style!;

    await show(tester, const Size(360, 740), battle(teams: false), clean: true);
    expect(find.byType(IconButton), findsNothing);
    expect(find.byKey(const ValueKey('battleClock')), findsOneWidget);
    expect([style(2, 'Я').color, style(1, 'Очень длинное имя бойца').color], [Colors.amberAccent, Colors.white]);
    expect(style(2, 'Я').fontWeight, isNot(style(1, 'Очень длинное имя бойца').fontWeight));
    expect(find.text('gone-and'), findsOneWidget);

    await show(tester, const Size(360, 740), battle(teams: true));
    expect([style(2, 'Я').color, style(1, 'Очень длинное имя бойца').color], [GamePalette.team(1, 1), GamePalette.team(2, 1)]);
  });
}
