import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/offscreen_target_indicator.dart';

/// Flame-хост арены: рисует последний снимок битвы, камера следует за игроком.
/// Мир не симулирует — только отображает состояние от сервера.
class DodgeGame extends FlameGame {
  final BattleView view;

  /// Сколько мировых единиц помещается по короткой стороне экрана.
  static const double visibleWorldSize = 800;

  late final PositionComponent _cameraAnchor;

  DodgeGame({required this.view});

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(view: view),
      EntitiesComponent(view),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(_cameraAnchor, snap: true);
    camera.viewport.add(
      OffscreenTargetIndicator(
        view: view,
        zoom: () => camera.viewfinder.zoom,
        viewportSize: () => camera.viewport.virtualSize,
      ),
    );
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = math.min(size.x, size.y);
    if (shortest > 0) {
      camera.viewfinder.zoom = shortest / visibleWorldSize;
    }
  }

  @override
  void update(double dt) {
    final me = view.me;
    if (me != null) {
      final p = view.extrapolate(me.position, me.velocity, DateTime.now());
      _cameraAnchor.position.setValues(p.x, p.y);
    }
    super.update(dt);
  }
}
