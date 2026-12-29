import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/sight_cone.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/enemy_indicators.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/magnet_indicator.dart';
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

  /// Радиус игрока, под который подобран [visibleWorldSize]; игрок вырос — обзор шире на столько же (TASK-194).
  static const double baseRadius = 18;

  /// Масштаб для игрока начального размера.
  double _baseZoom = 1;

  double _longest = 0;

  double _zoom() =>
      zoomForRange(zoomFor(_baseZoom, view.me?.radius ?? baseRadius), _longest, view.me?.fireRange ?? 0);

  /// Масштаб камеры для игрока радиуса [radius]: вокруг него видно столько же, сколько вокруг начального.
  static double zoomFor(double baseZoom, double radius) =>
      baseZoom * visibleWorldSize / (visibleWorldSize + 2 * math.max(0, radius - baseRadius));

  /// Стрелку видно шире (TASK-248): круг дальности [range] помещается по длинной стороне экрана [longest],
  /// но обзор растёт не больше чем вдвое. У мечника [range] 0 — масштаб прежний.
  static double zoomForRange(double zoom, double longest, double range) =>
      range > 0 ? math.min(zoom, math.max(zoom / 2, longest / (2 * (range + 15)))) : zoom;

  /// Сколько от середины экрана до его края по направлению [angle], ед.
  static double edgeAlong(Rect rect, double angle) => math.min(
    rect.width / 2 / math.max(1e-6, math.cos(angle).abs()),
    rect.height / 2 / math.max(1e-6, math.sin(angle).abs()),
  );

  late final PositionComponent _cameraAnchor;

  double _angle = 0;

  /// Поворот за целью: быстро за той же, плавно — к новому сопернику.
  final _turn = CameraTurn();

  /// Враг, на которого сейчас ориентирована камера (обычно — текущая цель);
  /// держится, пока сервер не прислал новую цель взамен выбывшей.
  String? _focusId;

  /// Куда смотрят бойцы и что видит игрок (TASK-262); зритель видит всех — у него [_sight] нет.
  final _gazes = Gazes();
  SightCone? _sight;

  /// Экран зрителя (TASK-99): выбывшие разваливаются на половины.
  final bool spectator;

  DodgeGame({required this.view, required this.profiles, this.spectator = false});

  /// Насколько правый стик сдвигает обзор (TASK-134): экранные оси, длина 0..1.
  Vec2 Function() viewShift = () => Vec2.zero;

  /// Сдвиг до упора — на половину короткой стороны экрана: игрок у её края.
  static const double maxViewShift = visibleWorldSize / 2;

  /// Текущий плавный сдвиг обзора, экранные оси, 0..1 (TASK-140).
  final _shift = SmoothShift();

  /// Сдвиг обзора в мире, ед: от игрока до центра экрана. Зритель сдвиг наблюдаемого не видит (TASK-157).
  Vec2 get cameraShift => CameraRotation.screenToWorld(_shift.value, _angle) * maxViewShift;

  /// Текущий угол камеры: им ввод относительно экрана переводится в мировой.
  double get cameraAngle => _angle;

  @override
  Color backgroundColor() => GamePalette.background;

  @override
  Future<void> onLoad() async {
    _cameraAnchor = PositionComponent();
    world.addAll([
      ArenaComponent(view: view, cameraAngle: () => _angle, sight: () => _sight),
      EntitiesComponent(
        view,
        profiles: profiles,
        cameraAngle: () => _angle,
        sight: () => _sight,
        gazes: _gazes,
        zoom: () => camera.viewfinder.zoom,
        artZoom: () => _baseZoom,
        visibleRect: () => camera.visibleWorldRect,
        pixelRatio: () => PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1,
      ),
      _cameraAnchor,
    ]);
    camera.viewfinder.anchor = Anchor.center;
    camera.follow(_cameraAnchor, snap: true);
    // Магнит и противники за краем экрана — и игроку, и зрителю (TASK-195).
    camera.viewport.addAll([
      EnemyIndicators(
        view: view,
        blind: () => !spectator && (view.value?.isMelee ?? false),
        zoom: () => camera.viewfinder.zoom,
        angle: () => _angle,
        anchor: () => camera.viewfinder.anchor,
        shift: () => cameraShift,
        viewportSize: () => camera.viewport.virtualSize,
      ),
      MagnetIndicator(
        view: view,
        zoom: () => camera.viewfinder.zoom,
        angle: () => _angle,
        anchor: () => camera.viewfinder.anchor,
        shift: () => cameraShift,
        viewportSize: () => camera.viewport.virtualSize,
      ),
    ]);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final shortest = math.min(size.x, size.y);
    if (shortest > 0) {
      _baseZoom = shortest / visibleWorldSize;
      _longest = math.max(size.x, size.y);
      camera.viewfinder.zoom = _zoom();
    }
  }

  @override
  void update(double dt) {
    final me = view.me;
    if (me != null) {
      final now = DateTime.now();
      final p = view.extrapolate(me.position, me.velocity, now, key: me.profileId);
      _shift.update(viewShift(), dt);

      // Текущая цель — вверху; цели нет — прежний враг камеры или ближайший.
      final enemy = CameraRotation.focusEnemy(
        me.position,
        me.profileId,
        [
          for (final p in view.value?.participants ?? const <BattleParticipant>[])
            if (!p.isFriend(me)) p,
        ],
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
      // В ближнем бою (TASK-262) камера не поворачивается: иначе выдавала бы, где невидимый враг.
      final state = view.value!;
      _angle = state.isMelee ? 0 : _turn.update(_focusId, desired, dt);

      camera.viewfinder.angle = _angle;
      camera.viewfinder.zoom = _zoom();
      final c = p + cameraShift;
      _cameraAnchor.position.setValues(c.x, c.y);

      if (state.isMelee) {
        _gazes.update(state, dt);
        if (!spectator) {
          final rect = camera.visibleWorldRect;
          final facing = _gazes.of(me);
          _sight = SightCone.of(state, me, p, facing, rect.longestSide, stray: _gazes.strayOf(me), angle: _gazes.angleOf(me), edge: edgeAlong(rect, facing));
        }
      }
    }
    if (!(view.value?.isMelee ?? false)) _sight = null;
    super.update(dt);
  }
}
