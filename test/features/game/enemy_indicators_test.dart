import 'dart:io';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/flame/enemy_indicators.dart';

BattleParticipant _p(String id, Vec2 at, {int rows = 1, SwordSkin skin = SwordSkin.rock, String? target, ParticipantState state = ParticipantState.active}) =>
    BattleParticipant(
      profileId: id,
      state: state,
      connected: true,
      position: at,
      velocity: Vec2.zero,
      radius: 18,
      lives: 5,
      invulnerableUntil: null,
      targetId: target,
      aim: Vec2.zero,
      primary: const BattleWeapon(WeaponPattern.single, Rarity.common, WeaponType.swords),
      swords: [for (var i = 0; i < rows; i++) const BattleSwordRow(count: 3)],
      skin: skin,
    );

BattleState _battle(List<BattleParticipant> participants) => BattleState(
  id: 'b',
  status: BattleStatus.started,
  mapWidth: 4000,
  mapHeight: 4000,
  projectiles: const [],
  pickups: const [],
  receivedAt: DateTime.now(),
  participants: participants,
);

/// Указатели ближайших противников (TASK-195).
void main() {
  List<String> chosen(List<BattleParticipant> others, {String? target}) {
    final me = _p('me', Vec2.zero, target: target);
    return EnemyIndicators.choose(_battle([me, ...others]), me, (p) => p.position.length > 300).map((p) => p.profileId).toList();
  }

  test('все противники за краем экрана в радиусе 600, ближний — последним (поверх); видимых и выбывших нет', () {
    expect(
      chosen([
        _p('far', const Vec2(601, 0)),
        _p('b', const Vec2(0, 590)),
        _p('visible', const Vec2(200, 0)),
        _p('a', const Vec2(-400, 0)),
        _p('out', const Vec2(500, 0), state: ParticipantState.eliminated),
      ]),
      ['b', 'a'],
    );
    expect(chosen([for (var i = 0; i < 9; i++) _p('$i', Vec2(400.0 + i, 0))]), hasLength(9));
  });

  test('выбранная цель — на любом расстоянии, один раз; на экране — нет', () {
    expect(chosen([_p('a', const Vec2(400, 0)), _p('t', const Vec2(3000, 0))], target: 't'), ['t', 'a']);
    expect(chosen([_p('t', const Vec2(400, 0))], target: 't'), ['t']);
    expect(chosen([_p('t', const Vec2(200, 0))], target: 't'), isEmpty);
  });

  test('рядов — сколько непустых', () {
    expect(EnemyIndicators.rows(_p('a', Vec2.zero, rows: 4)), 4);
    expect(EnemyIndicators.rows(_p('a', Vec2.zero, rows: 0)), 0);
  });

  test('TASK-194: игрок вырос — вокруг него видно столько же, сколько вокруг начального', () {
    double around(double radius) => 400 / DodgeGame.zoomFor(400 / DodgeGame.visibleWorldSize, radius) / 2 - radius;

    expect(around(18), closeTo(DodgeGame.visibleWorldSize / 2 - 18, 1e-6));
    expect(around(30), closeTo(around(18), 1e-6));
  });

  testWidgets('рисуется у края экрана', (tester) async {
    await tester.runAsync(() async {
      Future<(int, int)> draw(List<BattleParticipant> others, [String? save]) async {
        final view = BattleView('me')..value = _battle([_p('me', const Vec2(1000, 1000), target: 'a'), ...others]);
        final indicators = EnemyIndicators(
          view: view,
          zoom: () => 1,
          angle: () => 0,
          anchor: () => Anchor.center,
          shift: () => Vec2.zero,
          viewportSize: () => Vector2(400, 600),
        );
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder);
        if (save != null) canvas.drawColor(const Color(0xFF101E2D), BlendMode.src);
        indicators.render(canvas);
        final image = await recorder.endRecording().toImage(400, 600);
        if (save != null) File(save).writeAsBytesSync((await image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List());
        final data = (await image.toByteData())!;
        var edge = 0, middle = 0;
        for (var y = 0; y < 600; y++) {
          for (var x = 0; x < 400; x++) {
            if (data.getUint8((y * 400 + x) * 4 + 3) == 0) continue;
            (x > 100 && x < 300 && y > 100 && y < 500) ? middle++ : edge++;
          }
        }
        return (edge, middle);
      }

      final (edge, middle) = await draw([_p('a', const Vec2(1500, 1000))]);
      expect(edge, greaterThan(500));
      expect(middle, 0);
      expect(await draw([_p('a', const Vec2(1100, 1000))]), (0, 0));

      final out = Platform.environment['OUT'];
      if (out != null) {
        await draw([
          _p('a', const Vec2(1500, 900), rows: 3),
          _p('b', const Vec2(600, 950), rows: 1, skin: SwordSkin.scissors),
          _p('c', const Vec2(1050, 1600), rows: 6, skin: SwordSkin.paper),
          _p('d', const Vec2(900, 300), rows: 2, skin: SwordSkin.blade),
        ], out);
      }
    });
  });

  test('TASK-248: круг дальности стрелка — в пределах длинной стороны; у мечника масштаб прежний; шире не больше чем вдвое', () {
    double seen(double zoom, double longest) => longest / 2 / zoom;

    expect(DodgeGame.zoomForRange(0.75, 850, 0), 0.75);
    expect(seen(DodgeGame.zoomForRange(0.75, 850, 650), 850), closeTo(665, 1e-9));
    expect(DodgeGame.zoomForRange(0.75, 850, 300), 0.75);
    expect(DodgeGame.zoomForRange(0.75, 850, 5000), 0.375);
  });
}
