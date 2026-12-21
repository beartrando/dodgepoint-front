import 'dart:math' as math;

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/vec2.dart';

/// Где снаряд и куда летит (TASK-126). Место так же считает streaming
/// (projectile-flight.ts): менять только вместе.
class ProjectileFlight {
  final Vec2 position;
  final Vec2 velocity;

  const ProjectileFlight(this.position, this.velocity);

  /// Через [dt] секунд после того, как снаряд прислан.
  factory ProjectileFlight.of(battle_proto.BattleProjectile p, double dt) {
    if (p.hasWave()) return _wave(p.wave, p.age + dt);
    if (p.hasSpiral()) return _spiral(p.spiral, p.age + dt);

    final Vec2(:x, :y) = Vec2(p.position.x, p.position.y);
    final vx = p.velocity.x;
    final vy = p.velocity.y;
    final turn = p.turn;

    if (turn == 0) return ProjectileFlight(Vec2(x + vx * dt, y + vy * dt), Vec2(vx, vy));

    // Дуга: скорость поворачивает на turn рад/с.
    final sin = math.sin(turn * dt);
    final cos = math.cos(turn * dt);
    final along = sin / turn;
    final side = (1 - cos) / turn;

    return ProjectileFlight(
      Vec2(x + vx * along - vy * side, y + vy * along + vx * side),
      Vec2(vx * cos - vy * sin, vy * cos + vx * sin),
    );
  }

  static ProjectileFlight _wave(battle_proto.BattleProjectileWave w, double age) {
    final cos = math.cos(w.heading);
    final sin = math.sin(w.heading);
    final along = w.speed * age;
    final angle = w.waveNumber * along + w.phase;
    final side = w.amplitude * math.sin(angle);
    final sideSpeed = w.amplitude * w.waveNumber * w.speed * math.cos(angle);

    return ProjectileFlight(
      Vec2(w.origin.x + cos * along - sin * side, w.origin.y + sin * along + cos * side),
      Vec2(cos * w.speed - sin * sideSpeed, sin * w.speed + cos * sideSpeed),
    );
  }

  static ProjectileFlight _spiral(battle_proto.BattleProjectileSpiral s, double age) {
    final angle = s.angle + s.angularSpeed * age;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final radius = s.radialSpeed * age;
    final around = radius * s.angularSpeed;

    return ProjectileFlight(
      Vec2(s.origin.x + cos * radius, s.origin.y + sin * radius),
      Vec2(cos * s.radialSpeed - sin * around, sin * s.radialSpeed + cos * around),
    );
  }
}
