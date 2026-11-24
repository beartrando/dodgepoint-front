import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/entities.dart';
import 'package:front/features/game/domain/game_config.dart';
import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/domain/trajectory.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Config where enemies neither move nor shoot unless a test wants them to.
const _calm = GameConfig(
  enemySpeed: 0,
  enemyFireIntervalMin: 1000,
  enemyFireIntervalMax: 1000,
  enemyTurnIntervalMin: 1000,
  enemyTurnIntervalMax: 1000,
);

GameSession _session([GameConfig config = _calm]) =>
    GameSession(config: config, random: math.Random(1))..start();

Projectile _enemyShotAt(GameSession s, Vec2 at) => Projectile(
  owner: ProjectileOwner.enemy,
  trajectory: StraightTrajectory(start: at, direction: const Vec2(1, 0)),
  speed: 0,
  lifetime: 10,
);

void main() {
  group('start', () {
    test('level 1 has one enemy, 5 lives, player at arena center', () {
      final s = _session();
      expect(s.level, 1);
      expect(s.enemies, hasLength(1));
      expect(s.lives, 5);
      expect(s.player.position, s.arenaCenter);
      expect(s.pickup, isNotNull);
      expect(s.target, same(s.enemies.single));
    });

    test('enemies spawn away from the player', () {
      final s = _session();
      for (final e in s.enemies) {
        expect(
          e.position.distanceTo(s.player.position),
          greaterThanOrEqualTo(s.config.enemyMinSpawnDistance),
        );
      }
    });
  });

  group('movement', () {
    test('player moves in world coordinates and stays inside the arena', () {
      final s = _session();
      final start = s.player.position;
      s.update(0.5, const GameInput(move: Vec2(1, 0)));
      expect(s.player.position.x, closeTo(start.x + 130, 1e-6));
      expect(s.player.position.y, start.y);

      for (var i = 0; i < 200; i++) {
        s.update(0.05, const GameInput(move: Vec2(-1, -1)));
      }
      expect(s.player.position.x, s.config.playerRadius);
      expect(s.player.position.y, s.config.playerRadius);
    });

    test('enemies wander and stay inside the arena', () {
      final s = GameSession(
        config: const GameConfig(
          enemyFireIntervalMin: 1000,
          enemyFireIntervalMax: 1000,
        ),
        random: math.Random(3),
      )..start();
      final e = s.enemies.single;
      final start = e.position;
      for (var i = 0; i < 400; i++) {
        s.update(0.05, GameInput.idle);
        expect(e.position.x, inInclusiveRange(18, 1982));
        expect(e.position.y, inInclusiveRange(18, 1982));
      }
      expect(e.position, isNot(start));
    });
  });

  group('shooting', () {
    test('auto-fire shoots at the target on an interval', () {
      final s = _session();
      s.update(0.01, GameInput.idle);
      expect(
        s.projectiles.where((p) => p.owner == ProjectileOwner.player),
        hasLength(1),
      );
      s.update(0.3, GameInput.idle);
      expect(s.projectiles, hasLength(1));
      s.update(0.31, GameInput.idle);
      expect(s.projectiles, hasLength(2));
    });

    test('fire button adds a shot and respects the 0.2 s cooldown', () {
      final s = _session();
      expect(s.fireButton(), isTrue);
      expect(s.fireButton(), isFalse);
      s.update(0.21, GameInput.idle);
      expect(s.fireButton(), isTrue);
    });

    test('player shot destroys the enemy and the next level starts', () {
      final s = _session();
      final enemy = s.enemies.single;
      enemy.position = s.player.position + const Vec2(0, -200);

      final events = <GameEvent>[];
      s.onEvent = events.add;
      for (var i = 0; i < 40 && s.level == 1; i++) {
        s.update(0.02, GameInput.idle);
      }

      expect(
        events,
        containsAllInOrder([GameEvent.enemyDestroyed, GameEvent.levelStarted]),
      );
      expect(s.level, 2);
      expect(s.enemies, hasLength(2));
      expect(s.enemies, isNot(contains(enemy)));
      expect(s.lives, 6, reason: '+1 life per new level');
      expect(s.target, isNotNull);
    });

    test('horizontal aim shifts the shot end point to the right', () {
      final s = _session();
      final enemy = s.enemies.single;
      enemy.position = s.player.position + const Vec2(0, -300);
      s.update(0.001, const GameInput(aimX: 1));
      final shot = s.projectiles.single.trajectory as CurvedTrajectory;
      expect(shot.end, enemy.position + Vec2(s.config.aimMaxOffset, 0));
      expect(s.aimPointFor(enemy), shot.end);
    });

    test('offset shot misses an enemy standing still', () {
      final s = _session();
      final enemy = s.enemies.single;
      enemy.position = s.player.position + const Vec2(0, -300);
      for (var i = 0; i < 60; i++) {
        s.update(0.02, const GameInput(aimX: 1));
      }
      expect(s.enemies, contains(enemy));
    });

    test('enemy fires at the player when in range', () {
      final s = GameSession(
        config: const GameConfig(
          enemySpeed: 0,
          enemyFireIntervalMin: 0.1,
          enemyFireIntervalMax: 0.1,
        ),
        random: math.Random(2),
      )..start();
      s.enemies.single.position = s.player.position + const Vec2(300, 0);
      s.update(0.11, GameInput.idle);
      expect(
        s.projectiles.where((p) => p.owner == ProjectileOwner.enemy),
        hasLength(1),
      );
    });
  });

  group('lives', () {
    test('enemy hit costs one life and grants invulnerability', () {
      final s = _session();
      s.projectiles.add(_enemyShotAt(s, s.player.position));
      s.projectiles.add(_enemyShotAt(s, s.player.position));
      s.update(0.01, GameInput.idle);
      expect(s.lives, 4);
      expect(s.isInvulnerable, isTrue);

      s.update(1.0, GameInput.idle);
      s.projectiles.add(_enemyShotAt(s, s.player.position));
      s.update(0.01, GameInput.idle);
      expect(s.lives, 3);
    });

    test('pickup grants a life', () {
      final s = _session();
      final lives = s.lives;
      s.player.position = s.pickup!.position;
      s.update(0.001, GameInput.idle);
      expect(s.lives, lives + 1);
      expect(s.pickup, isNull);
    });

    test('lives have no upper limit', () {
      final s = _session();
      for (var i = 0; i < 10; i++) {
        s.player.position = s.pickup!.position;
        s.update(0.001, GameInput.idle);
        s.enemies.clear();
        s.update(0.001, GameInput.idle);
      }
      expect(s.lives, greaterThan(20));
    });

    test('zero lives ends the game once; start() resets to level 1', () {
      final s = _session(
        const GameConfig(
          startLives: 1,
          enemySpeed: 0,
          enemyFireIntervalMin: 1000,
          enemyFireIntervalMax: 1000,
        ),
      );
      final events = <GameEvent>[];
      s.onEvent = events.add;
      s.projectiles.add(_enemyShotAt(s, s.player.position));
      s.update(0.01, GameInput.idle);
      s.update(0.01, GameInput.idle);
      expect(s.isGameOver, isTrue);
      expect(events.where((e) => e == GameEvent.gameOver), hasLength(1));

      s.start();
      expect(s.isGameOver, isFalse);
      expect(s.level, 1);
      expect(s.lives, 1);
    });
  });

  group('levels', () {
    test('enemy count equals the level number', () {
      final s = _session();
      for (var level = 1; level <= 6; level++) {
        expect(s.level, level);
        expect(s.enemies, hasLength(level));
        s.enemies.clear();
        s.update(0.001, GameInput.idle);
      }
    });
  });

  group('target', () {
    test('switching walks the distance order and destroyed target is '
        'replaced by the nearest', () {
      final s = _session();
      s.enemies.clear();
      s.update(0.001, GameInput.idle); // level 2
      s.enemies.clear();
      s.update(0.001, GameInput.idle); // level 3
      final p = s.player.position;
      s.enemies[0].position = p + const Vec2(500, 0);
      s.enemies[1].position = p + const Vec2(0, 100);
      s.enemies[2].position = p + const Vec2(-300, 0);
      final near = s.enemies[1], mid = s.enemies[2], far = s.enemies[0];

      s.target = near;
      s.switchTarget(1);
      expect(s.target, same(mid));
      s.switchTarget(1);
      expect(s.target, same(far));
      s.switchTarget(1);
      expect(s.target, same(far));
      s.switchTarget(-1);
      expect(s.target, same(mid));

      // Destroy the current target with a player shot right on it.
      s.projectiles.add(
        Projectile(
          owner: ProjectileOwner.player,
          trajectory: StraightTrajectory(
            start: mid.position,
            direction: const Vec2(1, 0),
          ),
          speed: 0,
          lifetime: 10,
        ),
      );
      s.update(0.001, GameInput.idle);
      expect(s.enemies, isNot(contains(mid)));
      expect(s.target, same(near));
    });
  });
}
