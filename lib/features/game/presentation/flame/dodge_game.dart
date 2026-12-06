import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/offscreen_target_indicator.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Flame-хост арены: рисует последний снимок битвы. Камера следует за игроком.
/// Два вида: вращающийся мир (выбранная цель вверху экрана, игрок сдвинут вниз
/// от центра) и север вверху (игрок в центре). Смена вида — плавная.
/// Мир не симулирует — только отображает состояние от сервера.
class DodgeGame extends FlameGame {
  final BattleView view;

  /// Ник и аватарка участников, которые рисуются на их кружках.
  final ParticipantProfiles profiles;

  /// Сколько мировых единиц помещается по короткой стороне экрана.
  static const double visibleWorldSize = 800;

  /// Где на экране стоит игрок во вращающемся виде: на 20% ниже центра.
  static const double rotatingAnchorY = 0.7;

  /// Где на экране стоит игрок в виде «север вверху»: в центре.
  static const double northUpAnchorY = 0.5;

  /// Постоянная времени поворота камеры, с (≈95% поворота за 3τ).
  static const double rotationTau = 0.08;

  late final PositionComponent _cameraAnchor;

  double _angle = 0;
  bool _hasAngle = false;
  double _anchorY;

  /// Вид: true — мир вращается (цель вверху), false — север вверху.
  bool rotating;

  DodgeGame({required this.view, required this.profiles, this.rotating = true}) : _anchorY = rotating ? rotatingAnchorY : northUpAnchorY;

  /// Текущий угол камеры: им ввод относительно экрана переводится в мировой.
  double get cameraAngle => _angle;

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(view: view),
      EntitiesComponent(view, profiles: profiles, cameraAngle: () => _angle, zoom: () => camera.viewfinder.zoom),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor(0.5, _anchorY);
    camera.follow(_cameraAnchor, snap: true);
    camera.viewport.add(
      OffscreenTargetIndicator(
        view: view,
        zoom: () => camera.viewfinder.zoom,
        angle: () => _angle,
        anchor: () => camera.viewfinder.anchor,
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
      final now = DateTime.now();
      final p = view.extrapolate(me.position, me.velocity, now, key: me.profileId);
      _cameraAnchor.position.setValues(p.x, p.y);

      final target = view.target;
      final desired = !rotating
          ? 0.0
          : target == null || !target.isActive
              ? null
              : CameraRotation.targetUpAngle(p, view.extrapolate(target.position, target.velocity, now, key: target.profileId));

      // Без цели угол сохраняется; первый угол ставится сразу, дальше — плавно.
      if (desired != null) {
        _angle = _hasAngle ? CameraRotation.smooth(_angle, desired, dt, rotationTau) : desired;
        _hasAngle = true;
      }

      final anchorY = rotating ? rotatingAnchorY : northUpAnchorY;
      _anchorY += (anchorY - _anchorY) * (1 - math.exp(-dt / rotationTau));
      if ((camera.viewfinder.anchor.y - _anchorY).abs() > 1e-4) {
        camera.viewfinder.anchor = Anchor(0.5, _anchorY);
      }
      camera.viewfinder.angle = _angle;
    }
    super.update(dt);
  }
}
