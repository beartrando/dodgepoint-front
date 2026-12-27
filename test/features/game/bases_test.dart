import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as proto;
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/damage_marks.dart';
import 'package:front/features/game/presentation/elimination_marks.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/enemy_indicators.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/sword_breaks.dart';
import 'package:front/features/game/ui/widgets/teams_board.dart';
import 'package:front/features/game/ui/widgets/winner_panel.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Бой с базами (TASK-209).
void main() {
  final start = DateTime(2026, 12, 26);

  proto.BattleParticipant fighter(String id, int team, double x, {int respawns = 0, int lives = 5, int swords = 10}) =>
      proto.BattleParticipant()
        ..profileId = id
        ..state = proto.ParticipantState.PARTICIPANT_ACTIVE
        ..connected = true
        ..position = (proto.Vec2()..x = x..y = 1000)
        ..radius = 18
        ..lives = lives
        ..team = team
        ..respawns = respawns
        ..primary = (proto.BattleWeapon()..type = proto.WeaponType.WEAPON_TYPE_SWORDS)
        ..swordRows.add(proto.BattleSwordRow()..count = swords);

  BattleState battle(List<proto.BattleParticipant> fighters, {int tick = 1, int health = 2000, int winner = 0}) => BattleConverter.fromProto(
    proto.BattleObject()
      ..id = 'b'
      ..status = proto.BattleStatus.STARTED
      ..tick = tick
      ..worldTimeMs = tick * 50
      ..winnerTeam = winner
      ..participants.addAll(fighters)
      ..bases.addAll([
        for (final team in [1, 2, 3])
          proto.BattleBase()
            ..team = team
            ..health = team == 3 ? 0 : health
            ..power = team * 11,
      ]),
    // Место и полная прочность баз — из свойств битвы (TASK-252).
    properties: BattleProperties(
      id: 'b', status: BattleStatus.started, playerIds: const [], mapWidth: 0, mapHeight: 0,
      arena: BattleArena(bases: [
        for (final team in [1, 2, 3]) BattleBase(team: team, center: Vec2(team * 500, 500), radius: 150, health: 0, maxHealth: 3000),
      ]),
    ),
    receivedAt: start.add(Duration(milliseconds: tick * 50)),
  );

  test('базы, команды и победитель приходят с сервера', () {
    final state = battle([fighter('me', 1, 1000)], winner: 2);
    final base = state.baseOf(2)!;

    expect((base.center, base.radius, base.health, base.maxHealth, base.power), (const Vec2(1000, 500), 150.0, 2000, 3000, 22));
    expect((state.baseOf(3)!.isBroken, state.baseOf(4), state.winnerTeam, state.hasBases), (true, null, 2, true));
    expect(state.participants.single.team, 1);
    expect(BattleConverter.fromProto(proto.BattleObject()).hasBases, isFalse);
  });

  test('свои синие, чужие по порядку — красный, оранжевый, фиолетовый', () {
    expect([for (var t = 1; t <= 4; t++) GamePalette.team(t, 2)], [GamePalette.rivals[0], GamePalette.friends, GamePalette.rivals[1], GamePalette.rivals[2]]);
    expect([for (var t = 1; t <= 4; t++) GamePalette.team(t, 1)], [GamePalette.friends, ...GamePalette.rivals]);
  });

  test('TASK-256: цвета команд не меняются до конца боя, за кем бы ни смотрел зритель', () {
    final fighters = [fighter('a', 1, 0), fighter('b', 2, 100), fighter('c', 3, 200)];

    // Посторонний: синей остаётся команда первого, за кем смотрел, — и когда её бойца уже нет.
    final guest = BattleView('', viewerId: 'guest')..follow('b');
    expect(guest.side, 0);
    guest.value = battle(fighters);
    expect(guest.side, 2);
    guest
      ..follow('c')
      ..value = battle([fighters.first, fighters.last], tick: 2);
    expect(guest.side, 2);

    // Выбывший игрок смотрит дальше: синяя — его команда.
    final out = BattleView('', viewerId: 'a')..follow('c');
    out.value = battle([fighter('a', 1, 0)..state = proto.ParticipantState.PARTICIPANT_ELIMINATED, ...fighters.skip(1)]);
    expect(out.side, 1);
    out.value = battle(fighters.skip(1).toList(), tick: 2);
    expect(out.side, 1);

    // Новый бой — заново.
    out.value = BattleConverter.fromProto(proto.BattleObject()..id = 'next'..participants.addAll(fighters.skip(1)));
    expect(out.side, 3);
  });

  test('TASK-246: попали в базу — она вспыхивает и гаснет; пока цела — ровная', () {
    final view = BattleView('me')..value = battle([fighter('me', 1, 1000)]);
    final arena = ArenaComponent(view: view)..update(0.02);
    expect([arena.flash(1), arena.flash(2)], [0, 0]);

    view.value = battle([fighter('me', 1, 1000)], tick: 2, health: 1995);
    arena.update(0.02);
    expect(arena.flash(2), 1);
    arena.update(0.1);
    expect(arena.flash(2), closeTo(0.5, 1e-9));
    arena.update(0.2);
    expect(arena.flash(2), 0);
  });

  test('без команд никто не свой; указатели — не на своих', () {
    final state = battle([fighter('me', 1, 0), fighter('friend', 1, 400), fighter('rival', 2, 450)]);
    final [me, friend, rival] = state.participants;

    expect((me.isFriend(me), me.isFriend(friend), me.isFriend(rival)), (true, true, false));
    expect(EnemyIndicators.choose(state, me, (_) => true).map((p) => p.profileId), ['rival']);

    final [a, b] = battle([fighter('a', 0, 0), fighter('b', 0, 1)]).participants;
    expect(a.isFriend(b), isFalse);
  });

  test('появился у своей базы — сразу там, без проезда; мечи не ломались и ран нет, а гибель видна на прежнем месте', () {
    final view = BattleView('me');
    final breaks = SwordBreaks();
    final marks = EliminationMarks();
    final damage = DamageMarks();
    void show(BattleState s) {
      view.value = s;
      breaks.observe(view.me);
      marks.observe(s, s.receivedAt);
      damage.observe(s, s.receivedAt);
    }

    Vec2 at(DateTime now) => view.extrapolate(view.me!.position, view.me!.velocity, now, key: 'me');

    show(battle([fighter('me', 1, 1000)]));
    at(start.add(const Duration(milliseconds: 50)));

    final next = battle([fighter('me', 1, 1040, respawns: 1, lives: 1, swords: 2)], tick: 2);
    view.value = next;
    expect(breaks.observe(view.me), 0);
    marks.observe(next, next.receivedAt);
    damage.observe(next, next.receivedAt);

    expect(at(next.receivedAt).x, 1040);
    expect(damage.active(next.receivedAt), isEmpty);
    expect(marks.active(next.receivedAt).single.participant.position.x, 1000);
  });

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('прочность баз и мощь команд: своя первой, большие числа не выходят за край', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final large in [false, true]) {
      await pump(tester, Center(child: TeamsBoard(bases: battle([], health: 1000000).bases, myTeam: 2, large: large)));
      expect(tester.takeException(), isNull);
      expect(find.text('22'), findsOneWidget);
      expect(tester.getTopLeft(find.byKey(const ValueKey('team2'))).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('team1'))).dy));
    }
  });

  testWidgets('победа команды — её цветом', (tester) async {
    await pump(tester, WinnerPanel(name: () => null, title: S.current.teamVictory, color: GamePalette.friends, onExit: () {}));
    expect(find.text('Ваша команда победила!'), findsOneWidget);
    expect(tester.widget<Icon>(find.byIcon(Icons.emoji_events)).color, GamePalette.friends);
    await tester.pumpWidget(const SizedBox());
  });

  test('цвета команд различимы на полу арены', () {
    for (final ui.Color c in [GamePalette.friends, ...GamePalette.rivals]) {
      expect((c.computeLuminance() + 0.05) / (GamePalette.floor.computeLuminance() + 0.05), greaterThan(3));
    }
  });
}
