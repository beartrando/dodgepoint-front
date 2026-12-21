import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

BattleState _state({int lives = 5, List<BattleSwordSection> swords = const []}) => BattleState(
  id: 'b',
  status: BattleStatus.started,
  mapWidth: 200,
  mapHeight: 200,
  projectiles: const [],
  pickups: const [],
  receivedAt: DateTime.now(),
  participants: [
    BattleParticipant(
      profileId: 'enemy',
      state: ParticipantState.active,
      connected: true,
      position: const Vec2(100, 100),
      velocity: Vec2.zero,
      radius: 18,
      lives: lives,
      invulnerableUntil: null,
      targetId: null,
      aim: Vec2.zero,
      swords: swords,
      swordOrbit: 60,
      swordRadius: 12,
    ),
  ],
);

/// Отрисовка боя (TASK-116).
void main() {
  Future<Color Function(int x, int y)> draw(BattleView view, EntitiesComponent entities) async {
    final recorder = ui.PictureRecorder();
    entities.render(Canvas(recorder));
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
    swordSpin: 0,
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
          swords: const [BattleSwordSection(angle: 0, count: 1), BattleSwordSection(angle: 3.14159265, count: 1, wounded: 1)],
        );
      final pixel = await draw(view, entities(view));

      expect(pixel(165, 100), isSameColorAs(const Color(0xFFE0F2F1), threshold: 0.02));
      expect(pixel(35, 100), isSameColorAs(const Color(0xFFFF8A80), threshold: 0.02));
      expect(pixel(165, 112).a, 0);
    });
  });

  testWidgets('за экраном не рисуется ни боец, ни его мечи', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')..value = _state(swords: const [BattleSwordSection(angle: 0, count: 1)]);
      final pixel = await draw(view, entities(view, screen: const Rect.fromLTWH(500, 500, 100, 100)));

      expect(pixel(100, 100).a, 0);
      expect(pixel(165, 100).a, 0);
    });
  });
}
