import 'dart:math' as math;

import 'package:front/features/game/domain/entities.dart';
import 'package:front/features/game/domain/game_config.dart';
import 'package:front/features/game/domain/target_selector.dart';
import 'package:front/features/game/domain/trajectory.dart';
import 'package:front/features/game/domain/vec2.dart';

enum GameEvent { enemyDestroyed, playerHit, lifePicked, levelStarted, gameOver }

/// Continuous input for one simulation step.
class GameInput {
  /// Movement direction, length ≤ 1 (screen axes, y down).
  final Vec2 move;

  /// Lateral shot offset from the aim slider, -1 (left) .. 1 (right).
  final double aimX;

  const GameInput({this.move = Vec2.zero, this.aimX = 0});

  static const idle = GameInput();
}

/// Local, in-memory game simulation. Has no Flutter or Flame dependencies.
class GameSession {
  final GameConfig config;
  final math.Random _random;
  final TargetSelector _selector;

  void Function(GameEvent event)? onEvent;

  late Player player;
  final List<Enemy> enemies = [];
  final List<Projectile> projectiles = [];
  LifePickup? pickup;
  Enemy? target;

  int level = 0;
  int lives = 0;
  double invulnerableTime = 0;
  double _autoFireTimer = 0;
  double _fireButtonCooldown = 0;
  int _nextEnemyId = 0;

  /// Latest horizontal aim, kept so the aim marker can be drawn.
  double aimX = 0;

  GameSession({
    this.config = const GameConfig(),
    math.Random? random,
    TargetSelector selector = const TargetSelector(),
  }) : _random = random ?? math.Random(),
       _selector = selector {
    player = Player(arenaCenter);
  }

  Vec2 get arenaCenter => Vec2(config.arenaSize / 2, config.arenaSize / 2);

  bool get isGameOver => level > 0 && lives <= 0;

  bool get isInvulnerable => invulnerableTime > 0;

  /// Starts a new game from level 1.
  void start() {
    player = Player(arenaCenter);
    enemies.clear();
    projectiles.clear();
    pickup = null;
    target = null;
    lives = config.startLives;
    invulnerableTime = 0;
    _autoFireTimer = 0;
    _fireButtonCooldown = 0;
    aimX = 0;
    level = 0;
    _startLevel(1);
  }

  void update(double dt, GameInput input) {
    if (isGameOver || level == 0 || dt <= 0) return;

    aimX = input.aimX.clamp(-1.0, 1.0);
    invulnerableTime = math.max(0, invulnerableTime - dt);
    _fireButtonCooldown = math.max(0, _fireButtonCooldown - dt);

    _movePlayer(dt, input.move);
    _updateEnemies(dt);
    _autoFire(dt);
    _updateProjectiles(dt);
    _resolveHits();
    _resolvePickup();

    if (isGameOver) {
      onEvent?.call(GameEvent.gameOver);
      return;
    }

    if (enemies.isEmpty) {
      lives += config.livesPerLevel;
      _startLevel(level + 1);
    }
  }

  // --- Commands -----------------------------------------------------------

  /// Extra shot from the fire button. Returns whether a shot was fired.
  bool fireButton() {
    if (isGameOver || _fireButtonCooldown > 0) return false;
    if (!_firePlayerShot()) return false;
    _fireButtonCooldown = config.fireButtonCooldown;
    return true;
  }

  /// [direction] > 0: next farther enemy, < 0: next nearer enemy.
  void switchTarget(int direction) {
    if (isGameOver) return;
    target = _selector.step(
      enemies: enemies,
      from: player.position,
      current: target,
      direction: direction,
    );
  }

  /// Where a player shot fired now at [enemy] would be aimed.
  Vec2 aimPointFor(Enemy enemy) =>
      enemy.position + Vec2(aimX * config.aimMaxOffset, 0);

  // --- Internals ----------------------------------------------------------

  void _startLevel(int number) {
    level = number;
    projectiles.removeWhere((p) => p.owner == ProjectileOwner.enemy);
    for (var i = 0; i < number; i++) {
      enemies.add(_spawnEnemy());
    }
    pickup = LifePickup(
      _randomPointAwayFrom(
        player.position,
        config.pickupMinSpawnDistance,
        margin: config.pickupRadius * 2,
      ),
    );
    target = _selector.nearest(enemies, player.position);
    onEvent?.call(GameEvent.levelStarted);
  }

  Enemy _spawnEnemy() {
    return Enemy(
      id: _nextEnemyId++,
      position: _randomPointAwayFrom(
        player.position,
        config.enemyMinSpawnDistance,
        margin: config.enemyRadius * 2,
      ),
      direction: _randomDirection(),
      turnTimer: _randomBetween(
        config.enemyTurnIntervalMin,
        config.enemyTurnIntervalMax,
      ),
      // First shot is delayed a bit so a new level does not open with a volley.
      fireTimer: _randomBetween(
        config.enemyFireIntervalMin,
        config.enemyFireIntervalMax,
      ),
    );
  }

  void _movePlayer(double dt, Vec2 move) {
    final m = move.clampLength(1);
    if (m.lengthSquared > 1e-6) {
      player.heading = m.normalized();
    }
    player.position = _clampToArena(
      player.position + m * (config.playerSpeed * dt),
      config.playerRadius,
    );
  }

  void _updateEnemies(double dt) {
    final r = config.enemyRadius;
    final max = config.arenaSize - r;

    for (final e in enemies) {
      e.turnTimer -= dt;
      if (e.turnTimer <= 0) {
        e.direction = _randomDirection();
        e.turnTimer = _randomBetween(
          config.enemyTurnIntervalMin,
          config.enemyTurnIntervalMax,
        );
      }

      var p = e.position + e.direction * (config.enemySpeed * dt);
      var d = e.direction;
      // Bounce off the walls.
      if (p.x < r || p.x > max) d = Vec2(-d.x, d.y);
      if (p.y < r || p.y > max) d = Vec2(d.x, -d.y);
      e.direction = d;
      e.position = _clampToArena(p, r);

      e.fireTimer -= dt;
      if (e.fireTimer <= 0) {
        e.fireTimer = _randomBetween(
          config.enemyFireIntervalMin,
          config.enemyFireIntervalMax,
        );
        if (e.position.distanceTo(player.position) <= config.enemyFireRange) {
          _fireEnemyShot(e);
        }
      }
    }
  }

  void _fireEnemyShot(Enemy e) {
    final toPlayer = player.position - e.position;
    if (toPlayer.lengthSquared < 1e-6) return;
    final spread = (_random.nextDouble() * 2 - 1) * config.enemyAimSpread;
    projectiles.add(
      Projectile(
        owner: ProjectileOwner.enemy,
        trajectory: StraightTrajectory(
          start: e.position,
          direction: toPlayer.rotated(spread),
        ),
        speed: config.enemyProjectileSpeed,
        lifetime: config.enemyProjectileLifetime,
      ),
    );
  }

  void _autoFire(double dt) {
    _autoFireTimer = math.max(0, _autoFireTimer - dt);
    if (_autoFireTimer > 0) return;
    if (_firePlayerShot()) {
      _autoFireTimer = config.autoFireInterval;
    }
  }

  bool _firePlayerShot() {
    final t = target;
    if (t == null) return false;
    projectiles.add(
      Projectile(
        owner: ProjectileOwner.player,
        trajectory: CurvedTrajectory.aimed(
          start: player.position,
          target: t.position,
          lateralOffset: Vec2(aimX * config.aimMaxOffset, 0),
        ),
        speed: config.playerProjectileSpeed,
        lifetime: config.playerProjectileLifetime,
      ),
    );
    return true;
  }

  void _updateProjectiles(double dt) {
    final size = config.arenaSize;
    projectiles.removeWhere((p) {
      p.age += dt;
      final pos = p.trajectory.advance(p.speed * dt);
      return p.isExpired ||
          pos.x < 0 ||
          pos.y < 0 ||
          pos.x > size ||
          pos.y > size;
    });
  }

  void _resolveHits() {
    final enemyHitDist = config.enemyRadius + config.projectileRadius;
    final playerHitDist = config.playerRadius + config.projectileRadius;
    final destroyed = <Enemy>{};
    final spent = <Projectile>{};

    for (final p in projectiles) {
      if (p.owner == ProjectileOwner.player) {
        for (final e in enemies) {
          if (destroyed.contains(e)) continue;
          if (p.position.distanceSquaredTo(e.position) <=
              enemyHitDist * enemyHitDist) {
            destroyed.add(e);
            spent.add(p);
            break;
          }
        }
      } else if (p.position.distanceSquaredTo(player.position) <=
          playerHitDist * playerHitDist) {
        spent.add(p);
        if (!isInvulnerable && lives > 0) {
          lives -= 1;
          invulnerableTime = config.invulnerabilityDuration;
          onEvent?.call(GameEvent.playerHit);
        }
      }
    }

    projectiles.removeWhere(spent.contains);
    if (destroyed.isEmpty) return;

    enemies.removeWhere(destroyed.contains);
    for (var i = 0; i < destroyed.length; i++) {
      onEvent?.call(GameEvent.enemyDestroyed);
    }
    if (target == null || destroyed.contains(target)) {
      target = _selector.nearest(enemies, player.position);
    }
  }

  void _resolvePickup() {
    final p = pickup;
    if (p == null) return;
    final dist = config.playerRadius + config.pickupRadius;
    if (p.position.distanceSquaredTo(player.position) <= dist * dist) {
      pickup = null;
      lives += 1;
      onEvent?.call(GameEvent.lifePicked);
    }
  }

  Vec2 _clampToArena(Vec2 p, double radius) {
    final max = config.arenaSize - radius;
    return Vec2(p.x.clamp(radius, max), p.y.clamp(radius, max));
  }

  Vec2 _randomPointAwayFrom(
    Vec2 from,
    double minDistance, {
    required double margin,
  }) {
    final span = config.arenaSize - margin * 2;
    Vec2 candidate = arenaCenter;
    for (var i = 0; i < 50; i++) {
      candidate = Vec2(
        margin + _random.nextDouble() * span,
        margin + _random.nextDouble() * span,
      );
      if (candidate.distanceTo(from) >= minDistance) return candidate;
    }
    return candidate;
  }

  Vec2 _randomDirection() => Vec2.fromAngle(_random.nextDouble() * 2 * math.pi);

  double _randomBetween(double min, double max) =>
      min + _random.nextDouble() * (max - min);
}
