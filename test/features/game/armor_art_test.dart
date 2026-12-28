import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/armor_art.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

BattleParticipant _shooter({String id = 'me', double angle = 0, double arc = math.pi / 4, List<BattleEffect> effects = const []}) =>
    BattleParticipant(
      profileId: id,
      state: ParticipantState.active,
      connected: true,
      position: const Vec2(100, 100),
      velocity: Vec2.zero,
      radius: 18,
      lives: 5,
      invulnerableUntil: null,
      targetId: null,
      aim: Vec2.zero,
      fireRange: 60,
      armorAngle: angle,
      armorArc: arc,
      armorRadius: 32,
      effects: effects,
    );

/// Броня стрелка (TASK-258).
void main() {
  testWidgets('дуга там, где у сервера: своя и чужая; со щитом — другого цвета; круга дальности нет', (tester) async {
    await tester.runAsync(() async {
      Future<Color Function(int, int)> scene(BattleParticipant p) async {
        final view = BattleView('me')
          ..value = BattleState(
            id: 'b',
            status: BattleStatus.started,
            mapWidth: 200,
            mapHeight: 200,
            projectiles: const [],
            pickups: const [],
            receivedAt: DateTime.now(),
            participants: [p],
          );
        final recorder = ui.PictureRecorder();
        EntitiesComponent(
          view,
          profiles: ParticipantProfiles(),
          cameraAngle: () => 0,
          zoom: () => 1,
          visibleRect: () => Rect.largest,
          pixelRatio: () => 1,
        ).render(Canvas(recorder));
        final data = (await (await recorder.endRecording().toImage(200, 200)).toByteData())!;

        return (x, y) {
          final i = (y * 200 + x) * 4;
          return Color.fromARGB(data.getUint8(i + 3), data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
        };
      }

      final shield = BattleEffect(kind: BonusKind.shield, rarity: Rarity.common, until: DateTime.now().add(const Duration(minutes: 1)));
      final mine = await scene(_shooter());
      final other = await scene(_shooter(id: 'enemy'));
      final wide = await scene(_shooter(arc: math.pi / 2, effects: [shield]));

      for (final pixel in [mine, other]) {
        expect(pixel(132, 100).a, greaterThan(0.9));
        // 36° от середины: дальше 22,5°.
        expect(pixel(126, 81).a, 0);
        expect([for (final (x, y) in [(68, 100), (100, 40), (160, 100)]) pixel(x, y).a], everyElement(0));
      }
      expect(wide(126, 81).a, greaterThan(0.5));
      expect(wide(132, 100), isNot(isSameColorAs(mine(132, 100))));
    });
  });

  test('угол догоняет присланный по короткой стороне; после перерыва — сразу', () {
    final art = ArmorArt();
    expect(art.angleOf(_shooter(angle: 3), 0), 3);

    final next = art.angleOf(_shooter(angle: -3), 0.016);
    expect(next, inExclusiveRange(3, 2 * math.pi - 3));
    expect(math.cos(art.angleOf(_shooter(angle: -3), 0.4)), closeTo(math.cos(-3), 1e-3));
    expect(art.angleOf(_shooter(angle: 1), 5), 1);
  });
}
