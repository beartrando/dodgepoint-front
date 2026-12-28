import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

BattleState _state({double lives = 5, List<BattleSwordRow> swords = const [], List<BattleEffect> effects = const []}) => BattleState(
  id: 'b',
  status: BattleStatus.started,
  // Стены далеко: в стене мечи не рисуются (TASK-271).
  mapWidth: 2000,
  mapHeight: 2000,
  projectiles: const [],
  pickups: const [],
  receivedAt: DateTime.now(),
  participants: [
    BattleParticipant(
      profileId: 'enemy',
      state: ParticipantState.active,
      connected: true,
      position: const Vec2(1000, 1000),
      velocity: Vec2.zero,
      radius: 18,
      lives: lives,
      invulnerableUntil: null,
      targetId: null,
      aim: Vec2.zero,
      swords: swords,
      effects: effects,
      primary: effects.isEmpty ? null : const BattleWeapon(WeaponPattern.unknown, Rarity.common, WeaponType.swords),
      swordRadius: 12,
    ),
  ],
);

/// Отрисовка боя (TASK-116).
void main() {
  Future<Color Function(int x, int y)> draw(BattleView view, EntitiesComponent entities) async {
    final recorder = ui.PictureRecorder();
    // Боец — в центре арены, на картинке — в (100, 100).
    entities.render(Canvas(recorder)..translate(-900, -900));
    final data = (await (await recorder.endRecording().toImage(200, 200)).toByteData())!;

    return (x, y) {
      final i = (y * 200 + x) * 4;
      return Color.fromARGB(data.getUint8(i + 3), data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
    };
  }

  EntitiesComponent entities(BattleView view, {Rect screen = Rect.largest}) => EntitiesComponent(
    view,
    profiles: ParticipantProfiles(),
    cameraAngle: () => 0,
    zoom: () => 1,
    visibleRect: () => screen,
    pixelRatio: () => 1,
  );

  testWidgets('раненый краснеет, вокруг и над ним ничего не рисуется', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')..value = _state();
      final component = entities(view);

      final before = await draw(view, component);
      expect(before(100, 81), isNot(isSameColorAs(before(100, 100))));

      view.value = _state(lives: 3);
      final after = await draw(view, component);

      expect(after(100, 81).r, greaterThan(0.5));
      expect(after(100, 60).a, 0);
    });
  });

  testWidgets('клинок целого и раненого меча — на орбите, по радиусу', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')
        ..value = _state(
          swords: const [BattleSwordRow(count: 2, capacity: 12, wounded: 1)],
        );
      final pixel = await draw(view, entities(view));

      // Ряд (TASK-135): раненые — первые по счёту, первый меч — по углу ряда (вправо).
      // Рука (TASK-201): цвет вида у обеих, у раненой — красный контур и манжета.
      final wounded = pixel(165, 101);
      final whole = pixel(35, 101);
      bool red(Color c) => c.a == 1 && c.r - c.g > 0.5 && c.b > 0.1;
      int reds(int from) => [for (var x = from; x < from + 50; x++) for (var y = 85; y < 117; y++) pixel(x, y)].where(red).length;

      expect(wounded.b - wounded.r, greaterThan(0.4));
      expect(whole.b - whole.r, greaterThan(0.4));
      expect(reds(140), greaterThan(20));
      expect(reds(10), 0);
      expect(whole.a, 1);
      expect(pixel(165, 125).a, 0);
    });
  });

  testWidgets('TASK-236: щит — белое вокруг кружка, усиление — белая область рядов; без них — ничего', (tester) async {
    await tester.runAsync(() async {
      const rows = [BattleSwordRow(count: 4, capacity: 12)];
      Future<Color Function(int, int)> scene(List<BonusKind> kinds) async {
        final view = BattleView('me')
          ..value = _state(
            swords: rows,
            effects: [
              for (final kind in kinds)
                BattleEffect(kind: kind, rarity: Rarity.common, until: DateTime.now().add(const Duration(seconds: 5))),
            ],
          );
        return draw(view, entities(view));
      }

      final plain = await scene(const []);
      final shield = await scene(const [BonusKind.shield]);
      final boost = await scene(const [BonusKind.weaponBoost]);
      // Рядом с кружком и в ряду между руками.
      bool white(Color c) => c.a > 0.2 && (c.r - c.b).abs() < 0.05 && c.r >= c.a * 0.9;
      const body = (117, 117);

      expect([for (final p in [plain, shield, boost]) white(p(body.$1, body.$2))], [false, true, false]);
      expect([for (final p in [plain, shield, boost]) white(p(155, 155))], [false, false, true]);
    });
  });

  testWidgets('TASK-142: полный ряд — одной картинкой, мечи там же, где рисуются по одному', (tester) async {
    await tester.runAsync(() async {
      Future<List<Color>> at(BattleSwordRow row) async {
        final view = BattleView('me')..value = _state(swords: [row]);
        final pixel = await draw(view, entities(view));

        return [pixel(165, 101), pixel(35, 101), pixel(100, 36), pixel(165, 125)];
      }

      // Полный ряд из двух — картинкой; тот же ряд с раненым — по одному (раненый не рисуется картинкой).
      final ring = await at(const BattleSwordRow(count: 2, capacity: 2));
      final single = await at(const BattleSwordRow(count: 2, capacity: 3));

      expect(ring[0].a, 1);
      expect(ring[1].a, 1);
      expect(ring[3].a, 0);
      for (final c in ring.take(2)) {
        expect(c.b - c.r, greaterThan(0.4));
      }
      expect(single[0].a, 1);
    });
  });

  testWidgets('за экраном не рисуется ни боец, ни его мечи', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')..value = _state(swords: const [BattleSwordRow(count: 1, capacity: 12)]);
      final pixel = await draw(view, entities(view, screen: const Rect.fromLTWH(1400, 1400, 100, 100)));

      expect(pixel(100, 100).a, 0);
      expect(pixel(165, 100).a, 0);
    });
  });

  testWidgets('мечи за краем экрана не рисуются, на экране — рисуются (TASK-155)', (tester) async {
    await tester.runAsync(() async {
      BattleView view() => BattleView('me')
        ..value = _state(swords: const [BattleSwordRow(count: 12, capacity: 12, hilt: 27, length: 100)]);
      // Правый меч ряда (камень — в середине клинка) — около (170, 100), дальше кружка бойца; экран — полоса слева.
      final all = await draw(view(), entities(view()));
      final left = await draw(view(), entities(view(), screen: const Rect.fromLTWH(900, 900, 20, 200)));

      expect(all(170, 100).a, greaterThan(0));
      expect(left(170, 100).a, 0);
    });
  });
}
