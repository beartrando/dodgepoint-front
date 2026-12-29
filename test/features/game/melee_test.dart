import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/known_fighters.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/elimination_marks.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/blade_art.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';

/// Ближний бой с конусом обзора (TASK-262): «я» в центре арены 400×400, смотрю вправо.

BattleParticipant _fighter(String id, double x, double y, {double facing = 0, double lives = 3, int strikes = 0}) => BattleParticipant(
  profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, y), velocity: Vec2.zero, radius: 18,
  lives: lives, invulnerableUntil: null, targetId: null, aim: Vec2.zero, armorAngle: facing, strikes: strikes,
);

BattleState _state(List<BattleParticipant> participants, {List<BattleColumn> columns = const [], List<BattlePickup> pickups = const [], double viewAngle = 120}) => BattleState(
  id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 400, projectiles: const [], pickups: pickups,
  receivedAt: DateTime.now(), participants: participants, columns: columns, viewAngle: viewAngle,
);

SightCone _cone(BattleState state) => SightCone.of(state, state.participant('me')!, const Vec2(200, 200), 0, 600);

void main() {
  final me = _fighter('me', 200, 200);

  test('видно в конусе 120°, не за спиной и не за колонной; край за колонну не заходит', () {
    final open = _cone(_state([me]));
    expect(open.contains(const Vec2(300, 200)), isTrue);
    expect(open.contains(const Vec2(250, 280)), isTrue);
    expect(open.contains(const Vec2(230, 280)), isFalse);
    expect(open.contains(const Vec2(100, 200)), isFalse);
    expect(open.touches(const Vec2(195, 215), 5), isFalse);

    final shaded = _cone(_state([me], columns: const [BattleColumn(Vec2(280, 200), 30)]));
    expect(shaded.contains(const Vec2(340, 200)), isFalse);
    expect(shaded.contains(const Vec2(240, 200)), isTrue);
    expect(shaded.contains(const Vec2(300, 280)), isTrue);
    // Точно вперёд — до колонны, а не до края экрана.
    final ahead = shaded.outline.skip(1).where((p) => (p.y - 200).abs() < 1 && p.x > 200);
    expect(ahead.map((p) => p.x.round()), everyElement(250));
  });

  test('выбывший не видит ничего; разваливается сразу, при возвращении — нет', () {
    final down = _state([_fighter('me', 200, 200, lives: 0)]);
    expect(down.isDown(down.participant('me')!), isTrue);
    expect(_cone(down).outline, isEmpty);
    expect(_cone(down).contains(const Vec2(210, 200)), isFalse);

    final marks = EliminationMarks()
      ..observe(_state([me]), DateTime.now())
      ..observe(down, DateTime.now());
    expect(marks.active(DateTime.now()).single.left, isFalse);
    marks.observe(_state([me]), DateTime.now());
    expect(marks.active(DateTime.now()), hasLength(1));
    // В обычном бою ноль жизней у живого ничего не значит.
    expect(_state([_fighter('me', 0, 0, lives: 0)], viewAngle: 0).isDown(_fighter('me', 0, 0, lives: 0)), isFalse);
  });

  test('TASK-273: обломки лежат до возвращения, потом гаснут; увиденный уже лежащим не падает заново', () {
    final start = DateTime(2026);
    DateTime at(int ms) => start.add(Duration(milliseconds: ms));
    BattleState down() => _state([_fighter('me', 210, 200, lives: 0)]);

    final marks = EliminationMarks()
      ..observe(_state([me]), at(0))
      ..observe(down(), at(100))
      ..observe(down(), at(2900));
    final mark = marks.active(at(2900)).single;
    expect([mark.lying, mark.progress(at(100)), mark.progress(at(2900)), mark.presence(at(2900))], [true, 0, 1, 1]);
    expect(mark.participant.position.x, 210);

    marks.observe(_state([me]), at(3100));
    expect(marks.active(at(3300)).single.presence(at(3300)), closeTo(0.5, 1e-6));
    expect(marks.active(at(3100 + EliminationMarks.fadeLifetime.inMilliseconds)), isEmpty);

    final late = EliminationMarks()..observe(down(), at(0));
    expect(late.active(at(0)).single.progress(at(0)), 1);
  });

  test('TASK-273: бьёт то выпадом, то взмахом; рука начинает и кончает в покое, движется без скачков', () {
    final art = BladeArt(math.Random(1));
    art.progress(_fighter('a', 0, 0), 0);
    final moves = {for (var i = 1; i <= 30; i++) (art.progress(_fighter('a', 0, 0, strikes: i), i * 1.0), art.moveOf('a')).$2};
    expect(moves, BladeMove.values.toSet());

    for (final move in BladeMove.values) {
      expect([BladeArt.pose(move, 0), BladeArt.pose(move, 1)], everyElement(BladeArt.rest));
      for (var t = 0.0; t < 1; t += 0.01) {
        final a = BladeArt.pose(move, t);
        final b = BladeArt.pose(move, t + 0.01);
        expect((a.angle - b.angle).abs() + (a.reach - b.reach).abs() + (a.blade - b.blade).abs(), lessThan(0.45), reason: '$move $t');
      }
    }
    expect(BladeArt.pose(BladeMove.thrust, 0.5).reach, greaterThan(BladeArt.rest.reach + 0.4));
  });

  test('взмах — когда ударов стало больше, а не при первой встрече', () {
    final art = BladeArt();
    expect(art.progress(_fighter('a', 0, 0, strikes: 7), 1), 1);
    expect(art.progress(_fighter('a', 0, 0, strikes: 8), 2), 0);
    expect(art.progress(_fighter('a', 0, 0, strikes: 8), 2 + BladeArt.swing), closeTo(1, 1e-9));
  });

  test('с провода: взгляд, удары, обзор и сколько осталось', () {
    final properties = BattleConverter.propertiesFromProto(battle_proto.BattleProperties()
      ..id = 'b'
      ..map = (battle_proto.BattleMap()..width = 400..height = 400..viewAngle = 120..meleeDamage = 2..respawnDelay = 3));
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..remainingMs = 61000
      ..fighters = (battle_proto.BattleFighters()
        ..names.add(battle_proto.BattleFighterName()..number = 1..profileId = 'me')
        ..list.add(battle_proto.BattleFighter()..number = 1..armor = 16384..strikes = 4));
    KnownFighters().apply(battle, properties.arena);
    final state = BattleConverter.fromProto(battle, properties: properties);

    expect(state.participants.single.armorAngle, closeTo(math.pi / 2, 1e-6));
    expect(state.participants.single.strikes, 4);
    expect([state.viewAngle, state.meleeDamage, state.respawnDelay, state.remainingMs], [120, 2, 3, 61000]);
    expect(GameHud.clock(state.remainingMs), '1:01');
    expect(GameHud.clock(59001), '1:00');
  });

  test('идёт спиной — обзор вдвое уже и ближе, стоит или идёт вперёд — весь (TASK-275)', () {
    SightCone cone(Vec2 velocity, {double backward = 0.5}) {
      final fighter = BattleParticipant(
        profileId: 'me', state: ParticipantState.active, connected: true, position: const Vec2(200, 200), velocity: velocity, radius: 18,
        lives: 3, invulnerableUntil: null, targetId: null, aim: Vec2.zero, armorAngle: 0,
      );
      final state = BattleState(
        id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 400, projectiles: const [], pickups: const [],
        receivedAt: DateTime.now(), participants: [fighter], viewAngle: 120, backward: backward,
      );
      final gazes = Gazes()..update(state, 0.05);
      return SightCone.of(state, fighter, fighter.position, 0, 600, stray: gazes.strayOf(fighter), edge: 200);
    }

    for (final open in [cone(Vec2.zero), cone(const Vec2(90, 0)), cone(const Vec2(-90, 0), backward: 1)]) {
      expect([open.half, open.reach], [closeTo(math.pi / 3, 1e-6), closeTo(600, 1e-6)]);
    }
    final back = cone(const Vec2(-90, 0));
    expect([back.half, back.reach], [closeTo(math.pi / 6, 1e-6), closeTo(100, 1e-6)]);
    expect([back.contains(const Vec2(290, 200)), back.contains(const Vec2(310, 200))], [true, false]);
    final side = cone(const Vec2(0, 90));
    expect([side.half, side.reach], [closeTo(math.pi / 4, 1e-6), closeTo(150, 1e-6)]);
  });

  testWidgets('игроку видны только те, кто в конусе; зрителю — все', (tester) async {
    await tester.runAsync(() async {
      final state = _state([me, _fighter('ahead', 300, 200, facing: math.pi), _fighter('behind', 100, 200), _fighter('hidden', 330, 290)],
          columns: const [BattleColumn(Vec2(280, 255), 25)],
          pickups: const [BattlePickup(id: '1', position: Vec2(290, 130), radius: 14, bonus: BonusKind.heart), BattlePickup(id: '2', position: Vec2(120, 120), radius: 14, bonus: BonusKind.heart)]);
      final view = BattleView('me')..value = state;

      Future<bool Function(int, int)> draw(SightCone? cone, String name, {int opaque = 200}) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        ArenaComponent(view: view, sight: () => cone).render(canvas);
        final bare = ui.PictureRecorder();
        for (final c in [canvas, Canvas(bare)]) {
          EntitiesComponent(view, profiles: ParticipantProfiles(), cameraAngle: () => 0, zoom: () => 1, visibleRect: () => Rect.largest,
              pixelRatio: () => 1, sight: () => cone).render(c);
        }
        if (Platform.environment['SHOTS'] case final dir?) {
          final png = await (await recorder.endRecording().toImage(400, 400)).toByteData(format: ui.ImageByteFormat.png);
          File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
        }
        final data = (await (await bare.endRecording().toImage(400, 400)).toByteData())!;
        // Кружок непрозрачный, конус взгляда у зрителя — еле заметный.
        return (x, y) => data.getUint8((y * 400 + x) * 4 + 3) > opaque;
      }

      final mine = await draw(_cone(state), 'player');
      expect([mine(200, 200), mine(300, 200), mine(100, 200), mine(330, 290)], [true, true, false, false]);
      expect([mine(290, 130), mine(120, 120)], [true, false]);

      final all = await draw(null, 'spectator');
      expect([all(200, 200), all(300, 200), all(100, 200), all(330, 290), all(120, 120)], everyElement(isTrue));

      // Убитый (TASK-273) видит свои обломки, а противников — нет.
      view.value = _state([_fighter('me', 200, 200, lives: 0), _fighter('ahead', 300, 200, facing: math.pi)]);
      final dead = await draw(_cone(view.value!), 'dead', opaque: 100);
      expect([for (var x = 175; x < 225; x++) for (var y = 175; y < 225; y++) dead(x, y)].where((seen) => seen).length, greaterThan(500));
      expect(dead(300, 200), isFalse);
    });
  });
}
