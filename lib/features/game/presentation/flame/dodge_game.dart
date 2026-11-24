import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/offscreen_target_indicator.dart';
import 'package:front/features/game/presentation/game_controls.dart';

@immutable
class GameHudState {
  final int level;
  final int lives;
  final bool isGameOver;

  const GameHudState({
    required this.level,
    required this.lives,
    required this.isGameOver,
  });

  @override
  bool operator ==(Object other) =>
      other is GameHudState &&
      other.level == level &&
      other.lives == lives &&
      other.isGameOver == isGameOver;

  @override
  int get hashCode => Object.hash(level, lives, isGameOver);
}

/// Flame host for [GameSession]: runs the loop, keeps the camera on the
/// player and renders the session state.
class DodgeGame extends FlameGame {
  final GameSession session;
  final GameControls controls;
  late final ValueNotifier<GameHudState> hud;

  /// Largest simulated step; protects against huge jumps after a stall.
  static const double _maxStep = 1 / 20;

  late final PositionComponent _cameraAnchor;

  DodgeGame({required this.session, required this.controls}) {
    // Start before the widget mounts: onLoad runs during build, where
    // notifying HUD listeners is not allowed.
    controls.reset();
    session.start();
    hud = ValueNotifier(_hudState());
  }

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(arenaSize: session.config.arenaSize),
      EntitiesComponent(session),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(_cameraAnchor, snap: true);
    camera.viewport.add(
      OffscreenTargetIndicator(
        session: session,
        zoom: () => camera.viewfinder.zoom,
        viewportSize: () => camera.viewport.virtualSize,
      ),
    );
    _syncCameraAnchor();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = math.min(size.x, size.y);
    if (shortest > 0) {
      camera.viewfinder.zoom = shortest / session.config.visibleWorldSize;
    }
  }

  @override
  void update(double dt) {
    final step = dt.clamp(0.0, _maxStep);
    controls.flushCommands(session);
    session.update(step, controls.input);
    _syncCameraAnchor();
    super.update(dt);
    _publishHud();
  }

  void restart() {
    controls.reset();
    session.start();
    _syncCameraAnchor();
    _publishHud();
  }

  void _syncCameraAnchor() {
    final p = session.player.position;
    _cameraAnchor.position.setValues(p.x, p.y);
  }

  GameHudState _hudState() => GameHudState(
    level: session.level,
    lives: session.lives,
    isGameOver: session.isGameOver,
  );

  void _publishHud() => hud.value = _hudState();
}
