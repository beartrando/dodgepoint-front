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
import 'package:front/features/game/presentation/battle_heat.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/blade_art.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/flame/shield_art.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/features/game/ui/widgets/melee_badge.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';

/// Лутбоксы и рост в Shadow Commandos Zone (TASK-281): «я» в центре арены 400×400, смотрю вправо, обзор 90°.

final _later = DateTime.now().add(const Duration(minutes: 1));

BattleEffect _effect(BonusKind kind, [double strength = 1]) => BattleEffect(kind: kind, rarity: Rarity.common, until: _later, strength: strength);

BattleParticipant _fighter(String id, double x, double y, {double facing = 0, int power = 0, double radius = 18, double haste = 1, int strikes = 0, List<BattleEffect> effects = const []}) =>
    BattleParticipant(
      profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, y), velocity: Vec2.zero, radius: radius, lives: 3,
      invulnerableUntil: null, targetId: null, aim: Vec2.zero, armorAngle: facing, power: power, haste: haste, strikes: strikes, effects: effects,
    );

BattleZone _zone(BonusKind kind, double x, double y, double radius, [String owner = 'me']) =>
    BattleZone(kind: kind, ownerId: owner, center: Vec2(x, y), radius: radius, until: _later);

BattleState _state(List<BattleParticipant> participants, {List<BattleZone> zones = const [], List<BattlePickup> pickups = const [], double sight = 0, double hasteStep = 0}) => BattleState(
  id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 400, projectiles: const [], pickups: pickups,
  receivedAt: DateTime.now(), participants: participants, viewAngle: 90, zones: zones, sight: sight, hasteStep: hasteStep,
);

SightCone _cone(BattleState state) => SightCone.of(state, state.participant('me')!, const Vec2(200, 200), 0, 600);

void main() {
  test('за бойцом не видно, сам он виден (TASK-292); невидимый и лежащий не закрывают', () {
    SightCone past(BattleParticipant other) => _cone(_state([_fighter('me', 200, 200), other]));
    final shaded = past(_fighter('a', 280, 200));
    expect([shaded.contains(const Vec2(280, 200)), shaded.contains(const Vec2(340, 200)), shaded.contains(const Vec2(340, 260))], [true, false, true]);
    expect(past(_fighter('a', 280, 200, effects: [_effect(BonusKind.invisibility)])).contains(const Vec2(340, 200)), isTrue);
    // Край тени — по спине бойца.
    expect(shaded.outline.skip(1).where((p) => (p.y - 200).abs() < 1 && p.x > 200).map((p) => p.x.round()), everyElement(298));
  });

  test('щиты (TASK-302): серый, зелёный, синий, фиолетовый, белый — границы 2, 3, 5, 8 на коэффициент, дальше белый', () {
    final colors = [for (final n in [1, 2, 3, 4, 5, 6, 8, 9, 1000]) ShieldArt.color(n)];
    expect(colors.toSet(), hasLength(5));
    expect([for (final c in colors) colors.indexOf(c)], [0, 0, 2, 3, 3, 5, 5, 7, 7]);
    expect([for (final n in [4, 6, 10, 16, 17]) ShieldArt.color(n, 2)], [for (final n in [2, 3, 5, 8, 9]) ShieldArt.color(n)]);
    expect([for (final n in [2, 3, 5, 8]) ShieldArt.reach(n + 1) > ShieldArt.reach(n)], everyElement(isTrue));
  });

  test('«скорости» считаются по частоте ударов (TASK-297)', () {
    int count(double haste, double step) => BattleState(
      id: 'b', status: BattleStatus.started, mapWidth: 1, mapHeight: 1, projectiles: const [], pickups: const [], receivedAt: DateTime.now(), participants: const [], hasteStep: step,
    ).hastesOf(_fighter('a', 0, 0, haste: haste));
    expect([count(1, 0.1), count(1.3, 0.1), count(2, 0.1), count(1.3, 0)], [0, 3, 10, 0]);
  });

  group('круг видимости (TASK-307)', () {
    SightCone around(List<BattleParticipant> others, {double sight = 1.5, List<BattleEffect> effects = const []}) =>
        _cone(_state([_fighter('me', 200, 200, effects: effects), ...others], sight: sight));

    test('за спиной видно в круге, дальше — нет; растёт с чутьём; лежащий не видит', () {
      final cone = around(const []);
      expect([for (final x in [174.0, 172.0]) cone.contains(Vec2(x, 200))], [true, false]);
      expect(around(const [], effects: [_effect(BonusKind.sense, 100)]).contains(const Vec2(101, 200)), isTrue);
      expect(around(const [], sight: 0).contains(const Vec2(199, 200)), isFalse);
      // Край видимого — одной линией вокруг: впереди до края, сзади по кругу.
      final ends = cone.outline.map((p) => (p - const Vec2(200, 200)).length.round()).toSet();
      expect(ends, {27, 600});
    });

    test('вошёл краем — виден целиком; за колонной и за другим — нет', () {
      SightCone own(SightCone cone, double x) => cone.without(Vec2(x, 200), 18);
      expect([own(around(const []), 156).touches(const Vec2(156, 200), 18), own(around(const []), 154).touches(const Vec2(154, 200), 18)], [true, false]);
      expect(own(around(const []), 156).contains(const Vec2(139, 200)), isTrue);

      final sense = [_effect(BonusKind.sense, 150)];
      final behind = around([_fighter('a', 140, 200)], effects: sense);
      expect([behind.contains(const Vec2(140, 200)), behind.contains(const Vec2(90, 200)), behind.contains(const Vec2(140, 260))], [true, false, true]);
    });
  });

  test('наступившего на вспышку видят все, и невидимого (TASK-290)', () {
    final [me, plain, flashed] = [
      _fighter('me', 200, 200),
      _fighter('a', 100, 200, effects: [_effect(BonusKind.invisibility)]),
      _fighter('b', 100, 200, effects: [_effect(BonusKind.invisibility), _effect(BonusKind.reveal, 0.5)]),
    ];
    expect([BattleState.hides(plain, me), BattleState.hides(flashed, me), BattleState.isRevealed(flashed)], [true, false, true]);
  });

  test('«угол обзора» расширяет конус', () {
    expect(_cone(_state([_fighter('me', 200, 200)])).half, closeTo(math.pi / 4, 1e-9));
    expect(_cone(_state([_fighter('me', 200, 200, effects: [_effect(BonusKind.view, 180)])])).half, closeTo(math.pi / 2, 1e-9));
  });

  test('музыка не выдаёт невидимого, и с чутьём; видимого чутьё слышит и за спиной', () {
    Heat heat(BattleParticipant me, BattleParticipant other) => BattleHeat().observe(_state([me, other]), me, DateTime.now());
    final me = _fighter('me', 200, 200);

    expect(heat(me, _fighter('a', 300, 200)), Heat.fight);
    expect(heat(me, _fighter('a', 300, 200, effects: [_effect(BonusKind.invisibility)])), Heat.calm);
    expect(heat(_fighter('me', 200, 200, effects: [_effect(BonusKind.sense, 600)]), _fighter('a', 100, 200)), Heat.fight);
    expect(heat(_fighter('me', 200, 200, effects: [_effect(BonusKind.sense, 600)]), _fighter('a', 100, 200, effects: [_effect(BonusKind.invisibility)])), Heat.calm);
  });

  test('нож больше на 8 % за усиление, не больше чем вдвое; чаще удары — короче взмах', () {
    expect([BladeArt.growth(0), BladeArt.growth(5), BladeArt.growth(50)], [1, closeTo(1.4, 1e-9), 2]);
    final art = BladeArt()..progress(_fighter('a', 0, 0, haste: 2), 0);
    art.progress(_fighter('a', 0, 0, haste: 2, strikes: 1), 1);
    expect(art.progress(_fighter('a', 0, 0, haste: 2, strikes: 1), 1 + BladeArt.swing / 2), closeTo(1, 1e-9));
  });

  test('с провода: капканы с хозяином, сила бонуса, частота ударов', () {
    final battle = battle_proto.BattleObject()
      ..id = 'b'
      ..kills.add(battle_proto.BattleKill()..id = 7..killerId = 'me'..victimId = 'a'..weapon = battle_proto.KillWeapon.KILL_WEAPON_KNIFE)
      ..zones.add(battle_proto.BattleZone()..kind = battle_proto.BonusKind.BONUS_TRAP..owner = 1..radius = 14..center = (battle_proto.Vec2()..x = 5..y = 6))
      ..fighters = (battle_proto.BattleFighters()
        ..names.add(battle_proto.BattleFighterName()..number = 1..profileId = 'me')
        ..list.add(battle_proto.BattleFighter()..number = 1..haste = 130..effects.add(battle_proto.BattleEffect()..kind = battle_proto.BonusKind.BONUS_SENSE..strength = 600)));
    final properties = BattleConverter.propertiesFromProto(battle_proto.BattleProperties()..id = 'b'..map = (battle_proto.BattleMap()..width = 400..height = 400..viewAngle = 90..sight = 1.5..hasteGlow = 2..hasteStep = 0.1..shieldGlow = 3));
    KnownFighters().apply(battle, properties.arena);
    final state = BattleConverter.fromProto(battle, properties: properties);

    expect(state.zones.single, isA<BattleZone>().having((z) => (z.kind, z.ownerId, z.radius, z.center.x), 'зона', (BonusKind.trap, 'me', 14, 5)));
    expect(state.participants.single.haste, 1.3);
    expect([state.sight, state.hasteGlow, state.hasteStep, state.shieldGlow, state.hastesOf(state.participants.single)], [1.5, 2, closeTo(0.1, 1e-6), 3, 3]);
    expect(state.kills.single, isA<BattleKill>().having((k) => (k.id, k.killerId, k.victimId, k.weapon), 'строка', (7, 'me', 'a', KillWeapon.knife)));
    expect(state.participants.single.effect(BonusKind.sense)!.strength, 600);
  });

  testWidgets('«скорость» видна рядом с уроном, пока её нет — ничего лишнего', (tester) async {
    Future<void> show(double haste) => tester.pumpWidget(MaterialApp(home: MeleeBadge(damage: 4, haste: haste)));
    await show(1);
    expect(find.byKey(const ValueKey('meleeHaste')), findsNothing);
    await show(1.3);
    expect(find.text('+30%'), findsOneWidget);
  });

  testWidgets('видно только то, что положено: невидимый, чужой капкан, чутьё', (tester) async {
    await tester.runAsync(() async {
      Future<int Function(int, int)> draw(BattleState state, {bool spectator = false, String? name}) async {
        final view = BattleView('me')..value = state;
        final cone = spectator ? null : _cone(state);
        final entities = EntitiesComponent(view, profiles: ParticipantProfiles(), cameraAngle: () => 0, zoom: () => 1, visibleRect: () => Rect.largest,
            pixelRatio: () => 1, sight: () => cone);
        if (Platform.environment['SHOTS'] case final dir? when name != null) {
          final shot = ui.PictureRecorder();
          final canvas = Canvas(shot)..scale(2);
          ArenaComponent(view: view, sight: () => cone).render(canvas);
          entities.render(canvas);
          final png = await (await shot.endRecording().toImage(800, 800)).toByteData(format: ui.ImageByteFormat.png);
          File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
        }
        final bare = ui.PictureRecorder();
        entities.render(Canvas(bare));
        final data = (await (await bare.endRecording().toImage(400, 400)).toByteData())!;
        return (x, y) => data.getUint8((y * 400 + x) * 4 + 3);
      }

      final hidden = _fighter('ghost', 300, 200, effects: [_effect(BonusKind.invisibility)]);
      final behind = _fighter('behind', 100, 200);
      final trap = _zone(BonusKind.trap, 260, 170, 14, 'ghost');

      final plain = await draw(_state([_fighter('me', 200, 200), hidden, behind], zones: [trap]));
      expect([plain(300, 200), plain(100, 200)], [0, 0]);
      // Чужая ловушка заметна, но плохо (TASK-290).
      expect(plain(260, 170), inInclusiveRange(30, 110));

      final sense = await draw(_state([_fighter('me', 200, 200, effects: [_effect(BonusKind.sense, 600)]), hidden, behind]));
      expect(sense(300, 200), 0);
      expect(sense(100, 200), greaterThan(200));

      final all = await draw(_state([_fighter('me', 200, 200), hidden, behind], zones: [trap]), spectator: true);
      expect([all(300, 200), all(100, 200), all(260, 170)], everyElement(greaterThan(60)));

      // Зрителю без теней ловушки — с яркой обводкой, с тенями — еле заметны.
      final watched = _state([_fighter('me', 200, 200), _fighter('far', 330, 230)], zones: [trap, _zone(BonusKind.reveal, 280, 215, 14, '')]);
      final open = await draw(watched, spectator: true, name: 'traps_open');
      final dark = await draw(watched, name: 'traps_dark');
      expect([open(278, 170), open(298, 215)], everyElement(greaterThan(200)));
      expect([dark(278, 170), dark(298, 215)], everyElement(lessThan(60)));

      final own = await draw(_state([_fighter('me', 200, 200)], zones: [_zone(BonusKind.trap, 260, 170, 14)]));
      expect(own(260, 170), greaterThan(150));

      BattleState caught(double left) => _state([
        _fighter('me', 200, 200, effects: [BattleEffect(kind: BonusKind.trap, rarity: Rarity.common, strength: 2, until: DateTime.now().add(Duration(milliseconds: (left * 1000).round())))]),
      ]);
      // Дуга вокруг попавшегося (TASK-282) убывает по часовой: в начале полная, под конец слева пусто.
      final fresh = await draw(caught(1.9), name: 'caught');
      final late = await draw(caught(0.7), name: 'caught_late');
      expect([fresh(171, 200), fresh(200, 171)], everyElement(greaterThan(200)));
      expect(late(171, 200), lessThan(fresh(171, 200)));

      const kinds = [BonusKind.heart, BonusKind.weaponBoost, BonusKind.haste, BonusKind.view, BonusKind.invisibility, BonusKind.dash, BonusKind.sense, BonusKind.trap];
      await draw(
        _state(
          [
            _fighter('me', 200, 230, power: 10, radius: 18 * 1.6),
            _fighter('small', 110, 230),
            _fighter('ghost', 290, 230, effects: [_effect(BonusKind.invisibility)]),
            _fighter('caught', 110, 300, effects: [_effect(BonusKind.trap, 2)]),
          ],
          zones: [_zone(BonusKind.trap, 200, 310, 14)],
          pickups: [for (var i = 0; i < kinds.length; i++) BattlePickup(id: '$i', position: Vec2(60 + i * 35, 140), radius: 14, bonus: kinds[i])],
        ),
        spectator: true,
        name: 'gear',
      );
      BattleEffect shields(int n) => BattleEffect(kind: BonusKind.shield, rarity: Rarity.common, until: _later, strength: 1, charges: n);
      await draw(
        _state([
          _fighter('me', 60, 200),
          for (final (i, n) in const [1, 2, 3, 5, 8, 13].indexed) _fighter('s$n', 50.0 + i % 3 * 130, i < 3 ? 90 : 320, effects: [shields(n)]),
          _fighter('lit', 240, 200, effects: [_effect(BonusKind.reveal, 0.5)]),
        ], zones: [_zone(BonusKind.reveal, 120, 210, 14, ''), _zone(BonusKind.trap, 160, 210, 14)]),
        spectator: true,
        name: 'shields',
      );
      await draw(
        _state([_fighter('me', 200, 200), _fighter('near', 270, 190), _fighter('far', 340, 180), _fighter('side', 300, 250)],
            zones: [_zone(BonusKind.reveal, 260, 225, 14, ''), _zone(BonusKind.trap, 330, 215, 14, 'far')]),
        name: 'shade',
      );
      // Круг видимости (TASK-307): кто коснулся его краем — виден целиком и за спиной; свечение ножа — по «скоростям» (TASK-297).
      final near = await draw(
        _state([_fighter('me', 200, 200, effects: [_effect(BonusKind.sense, 90)]), _fighter('touch', 95, 200), _fighter('beyond', 200, 320),
          for (final (i, n) in const [1, 3, 5, 8, 9].indexed) _fighter('h$n', 290.0 + i % 2 * 40, 130.0 + i * 35, haste: 1 + n * 0.1)], sight: 1.5, hasteStep: 0.1),
        name: 'circle',
      );
      expect([near(95, 200), near(80, 200)], everyElement(greaterThan(200)));
      expect(near(200, 320), 0);
      final blades = await draw(_state([for (final (i, n) in const [0, 1, 3, 5, 8, 9].indexed) _fighter('h$n', 60.0 + i * 55, 200, haste: 1 + n * 0.1)], hasteStep: 0.1), spectator: true, name: 'blades');
      // Сбоку от клинка: у «скорости» светится, без неё — пол.
      expect([blades(85, 210), blades(140, 210)], [lessThan(60), greaterThan(60)]);
      await draw(_state([_fighter('me', 200, 200, effects: [_effect(BonusKind.view, 180)]), _fighter('a', 300, 160, facing: math.pi)]), name: 'gear_view');
    });
  });
}
