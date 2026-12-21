import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/known_projectiles.dart';
import 'package:front/features/game/infrastructure/projectile_flight.dart';

/// Снаряды по снимкам с одними изменениями (TASK-126).
void main() {
  battle_proto.Vec2 vec(double x, double y) => battle_proto.Vec2()
    ..x = x
    ..y = y;

  battle_proto.BattleProjectile shot(String id, double x) => battle_proto.BattleProjectile()
    ..id = id
    ..position = vec(x, 0)
    ..velocity = vec(100, 0);

  battle_proto.BattleObject snapshot(
    int time,
    List<battle_proto.BattleProjectile> shots, {
    List<String>? removed,
    String id = 'b',
  }) => battle_proto.BattleObject()
    ..id = id
    ..projectileTimeMs = time
    ..projectiles.addAll(shots)
    ..projectileChanges = removed != null
    ..removedProjectileIds.addAll(removed ?? const []);

  void near(Vec2 actual, double x, double y) {
    expect(actual.x, closeTo(x, 0.01));
    expect(actual.y, closeTo(y, 0.01));
  }

  test('присланный снаряд летит сам; новые, исчезнувшие и другой бой учтены', () {
    final known = KnownProjectiles();
    Map<String, int> apply(battle_proto.BattleObject battle) => {
      for (final p in known.apply(battle)) p.id: p.position.x.round(),
    };

    expect(apply(snapshot(1000, [shot('1', 0)])), {'1': 0});
    expect(apply(snapshot(1100, [shot('2', 0)], removed: [])), {'1': 10, '2': 0});
    expect(apply(snapshot(1200, [shot('1', 50)], removed: [])), {'1': 50, '2': 10});
    expect(apply(snapshot(1300, [], removed: ['1'])), {'2': 20});
    expect(apply(snapshot(0, [shot('9', 9)])), {'9': 9});
    expect(apply(snapshot(0, [], removed: [], id: 'other')), <String, int>{});
  });

  test('дуга, волна и спираль — место и скорость', () {
    final arc = ProjectileFlight.of(shot('a', 0)..turn = math.pi / 2, 1);
    near(arc.position, 200 / math.pi, 200 / math.pi);
    near(arc.velocity, 0, 100);

    final wave = battle_proto.BattleProjectile()
      ..age = 0.5
      ..wave = (battle_proto.BattleProjectileWave()
        ..origin = vec(10, 20)
        ..heading = math.pi / 2
        ..speed = 100
        ..amplitude = 30
        ..waveNumber = math.pi / 200);
    near(ProjectileFlight.of(wave, 0.5).position, -20, 120);
    near(ProjectileFlight.of(wave, 0.5).velocity, 0, 100);

    final spiral = battle_proto.BattleProjectile()
      ..spiral = (battle_proto.BattleProjectileSpiral()
        ..origin = vec(10, 20)
        ..radialSpeed = 100
        ..angularSpeed = math.pi / 2);
    near(ProjectileFlight.of(spiral, 1).position, 10, 120);
    near(ProjectileFlight.of(spiral, 1).velocity, -100 * math.pi / 2, 100);
  });
}
