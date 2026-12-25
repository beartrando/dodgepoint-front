import 'dart:ui';

import 'package:flame/components.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/magnet_indicator.dart';

BattlePickup _p(String id, Vec2 at, BonusKind bonus) => BattlePickup(id: id, position: at, radius: 14, bonus: bonus);

void main() {
  test('TASK-195: все магниты в радиусе 600, ближний последним; остальное — нет', () {
    final pickups = [
      _p('a', const Vec2(10, 0), BonusKind.unknown),
      _p('b', const Vec2(300, 0), BonusKind.magnet),
      _p('c', const Vec2(0, -200), BonusKind.magnet),
      _p('d', const Vec2(0, 601), BonusKind.magnet),
    ];

    expect(MagnetIndicator.near(pickups, Vec2.zero).map((p) => p.id), ['b', 'c']);
  });

  test('TASK-143: значок — у края экрана по направлению на магнит', () {
    const size = Size(400, 300);
    const origin = Offset(200, 150);

    expect(MagnetIndicator.edgePoint(origin, const Offset(1000, 0), size, 30), const Offset(370, 150));
    expect(MagnetIndicator.edgePoint(origin, const Offset(0, -1000), size, 30), const Offset(200, 30));
    expect(MagnetIndicator.edgePoint(origin, Offset.zero, size, 30), isNull);
  });

  testWidgets('TASK-143: магнит вне экрана — значок с расстоянием у края, на экране — ничего', (tester) async {
    await tester.runAsync(() async {
      Future<List<int>> draw(Vec2 magnet) async {
        final view = BattleView('me')
          ..value = BattleState(
            id: 'b',
            status: BattleStatus.started,
            mapWidth: 4000,
            mapHeight: 4000,
            projectiles: const [],
            pickups: [_p('m', magnet, BonusKind.magnet)],
            receivedAt: DateTime.now(),
            participants: const [
              BattleParticipant(
                profileId: 'me',
                state: ParticipantState.active,
                connected: true,
                position: Vec2(1000, 1000),
                velocity: Vec2.zero,
                radius: 18,
                lives: 5,
                invulnerableUntil: null,
                targetId: null,
                aim: Vec2.zero,
              ),
            ],
          );
        final indicator = MagnetIndicator(
          view: view,
          zoom: () => 1,
          angle: () => 0,
          anchor: () => Anchor.center,
          shift: () => Vec2.zero,
          viewportSize: () => Vector2(400, 300),
        );
        final recorder = PictureRecorder();
        indicator.render(Canvas(recorder));
        final image = await recorder.endRecording().toImage(400, 300);
        final bytes = (await image.toByteData())!;
        int alpha(int x, int y) => bytes.getUint8((y * 400 + x) * 4 + 3);
        return [alpha(366, 150), alpha(200, 150), alpha(30, 150)];
      }

      expect(await draw(const Vec2(1500, 1000)), [isNonZero, 0, 0]);
      expect(await draw(const Vec2(1050, 1000)), [0, 0, 0]);
    });
  });
}
