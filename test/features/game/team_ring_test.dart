import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Кольцо команды (TASK-277): втрое шире обычного.
void main() {
  BattleParticipant fighter(String id, double x, int team, {double lives = 3}) => BattleParticipant(
    profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, 100), velocity: Vec2.zero, radius: 20,
    lives: lives, invulnerableUntil: null, targetId: null, aim: Vec2.zero, team: team,
  );

  testWidgets('в бою команд кольцо втрое шире, без команд — прежнее', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')
        ..value = BattleState(
          id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 200, projectiles: const [], pickups: const [],
          receivedAt: DateTime.now(), viewAngle: 120,
          participants: [fighter('me', 60, 1), fighter('rival', 160, 2), fighter('single', 260, 0)],
        );
      final profiles = ParticipantProfiles();
      for (final id in ['me', 'rival', 'single']) {
        profiles.set(id, avatar: ProfileAvatar.preset(1), nickname: '');
      }
      const zoom = 4.0;
      final recorder = ui.PictureRecorder();
      EntitiesComponent(view, profiles: profiles, cameraAngle: () => 0, zoom: () => zoom, visibleRect: () => Rect.largest, pixelRatio: () => 1)
          .render(Canvas(recorder)..scale(zoom));
      final image = await recorder.endRecording().toImage(1300, 800);
      if (Platform.environment['SHOTS'] case final dir?) {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/ring.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
      final data = (await image.toByteData())!;

      // Ширина кольца прямо над центром, ед.: от прозрачного до аватарки.
      double ring(double x) {
        final px = (x * zoom).round();
        int at(int y) => data.getUint32((y * 1300 + px) * 4);
        var y = 200;
        while (at(y) & 0xFF < 255) {
          y++;
        }
        final color = at(y);
        final from = y;
        while (at(y) == color) {
          y++;
        }
        return (y - from) / zoom;
      }

      expect(ring(260), closeTo(4, 0.5));
      expect(ring(60), closeTo(12, 0.5));
      expect(ring(160), closeTo(12, 0.5));
    });
  });
}
