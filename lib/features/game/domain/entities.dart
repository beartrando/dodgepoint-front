import 'package:front/features/game/domain/trajectory.dart';
import 'package:front/features/game/domain/vec2.dart';

class Player {
  Vec2 position;

  /// Last non-zero movement direction, used for drawing the heading.
  Vec2 heading = const Vec2(0, -1);

  Player(this.position);
}

class Enemy {
  final int id;
  Vec2 position;
  Vec2 direction;
  double turnTimer;
  double fireTimer;

  Enemy({
    required this.id,
    required this.position,
    required this.direction,
    required this.turnTimer,
    required this.fireTimer,
  });
}

enum ProjectileOwner { player, enemy }

class Projectile {
  final ProjectileOwner owner;
  final Trajectory trajectory;
  final double speed;
  final double lifetime;
  double age = 0;

  Projectile({
    required this.owner,
    required this.trajectory,
    required this.speed,
    required this.lifetime,
  });

  Vec2 get position => trajectory.position;

  bool get isExpired => age >= lifetime;
}

class LifePickup {
  final Vec2 position;

  const LifePickup(this.position);
}
