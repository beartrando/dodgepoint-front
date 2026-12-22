import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/magnet_indicator.dart';
import 'package:front/features/game/presentation/flame/offscreen_target_indicator.dart';
import 'package:front/features/game/presentation/flame/smooth_shift.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

/// Flame-хост арены: рисует последний снимок битвы. Камера следует за игроком.
/// Игрок в центре экрана, мир вращается так, что выбранная цель — вверху.
/// С мечами правый стик сдвигает обзор от игрока ([viewShift], TASK-134).
/// Мир не симулирует — только отображает состояние от сервера.
class DodgeGame extends FlameGame {
  final BattleView view;

  /// Ник и аватарка участников, которые рисуются на их кружках.
  final ParticipantProfiles profiles;

  /// Сколько мировых единиц помещается по короткой стороне экрана; TASK-76 — крупнее в 1.5 раза (было 800).
  static const double visibleWorldSize = 800 / 1.5;

  late final PositionComponent _cameraAnchor;

  double _angle = 0;

  /// Поворот за целью: быстро за той же, плавно — к новому сопернику.
  final _turn = CameraTurn();

  /// Враг, на которого сейчас ориентирована камера (обычно — текущая цель);
  /// держится, пока сервер не прислал новую цель взамен выбывшей.
  String? _focusId;

  /// Экран зрителя (TASK-99): выбывшие разваливаются на половины.
  final bool spectator;

  DodgeGame({required this.view, required this.profiles, this.spectator = false});

  /// Насколько правый стик сдвигает обзор (TASK-134): экранные оси, длина 0..1.
  Vec2 Function() viewShift = () => Vec2.zero;

  /// Сдвиг до упора — на половину короткой стороны экрана: игрок у её края.
  static const double maxViewShift = visibleWorldSize / 2;

  /// Текущий плавный сдвиг обзора, экранные оси, 0..1 (TASK-140).
  final _shift = SmoothShift();

  /// Зритель (TASK-149): сдвиг обзора наблюдаемого из снимков, плавно, ед в мире.
  Vec2 _watchedLook = Vec2.zero;

  /// Как быстро камера зрителя догоняет сдвиг наблюдаемого, с.
  static const double watchedLookLag = 0.15;

  /// Сдвиг обзора в мире, ед: от игрока до центра экрана. У зрителя — как у наблюдаемого (TASK-149).
  Vec2 get cameraShift => spectator ? _watchedLook : CameraRotation.screenToWorld(_shift.value, _angle) * maxViewShift;

  /// Текущий угол камеры: им ввод относительно экрана переводится в мировой.
  double get cameraAngle => _angle;

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(view: view),
      EntitiesComponent(
        view,
        profiles: profiles,
        cameraAngle: () => _angle,
        zoom: () => camera.viewfinder.zoom,
        visibleRect: () => camera.visibleWorldRect,
        pixelRatio: () => PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1,
        showEliminations: spectator,
      ),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(_cameraAnchor, snap: true);
    camera.viewport.add(
      OffscreenTargetIndicator(
        view: view,
        zoom: () => camera.viewfinder.zoom,
        angle: () => _angle,
        anchor: () => camera.viewfinder.anchor,
        shift: () => cameraShift,
        viewportSize: () => camera.viewport.virtualSize,
      ),
    );
    if (!spectator) {
      camera.viewport.add(
        MagnetIndicator(
          view: view,
          zoom: () => camera.viewfinder.zoom,
          angle: () => _angle,
          anchor: () => camera.viewfinder.anchor,
          shift: () => cameraShift,
          viewportSize: () => camera.viewport.virtualSize,
        ),
      );
    }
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
      _shift.update(viewShift(), dt);
      if (spectator) {
        final k = 1 - math.exp(-dt / watchedLookLag);
        _watchedLook = _watchedLook + (me.look - _watchedLook) * k;
      }

      // Текущая цель — вверху; цели нет — прежний враг камеры или ближайший.
      final enemy = CameraRotation.focusEnemy(
        me.position,
        me.profileId,
        view.value?.participants ?? const [],
        targetId: me.targetId,
        currentId: _focusId,
      );
      _focusId = enemy?.profileId;
      final desired = enemy == null
          ? null
          : CameraRotation.targetUpAngle(
              p,
              view.extrapolate(enemy.position, enemy.velocity, now, key: enemy.profileId),
            );

      // Без врагов угол сохраняется; первый угол ставится сразу (CameraTurn).
      _angle = _turn.update(_focusId, desired, dt);

      camera.viewfinder.angle = _angle;
      final c = p + cameraShift;
      _cameraAnchor.position.setValues(c.x, c.y);
    }
    super.update(dt);
  }
}
