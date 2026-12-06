import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

Offset _o(Vec2 v) => Offset(v.x, v.y);

/// Рисует объекты последнего снимка битвы: участников, снаряды, бонусы,
/// выбранную цель и точку прицеливания. Если у участника есть аватарка,
/// она рисуется внутри кружка, а цвет «свой/враг» остаётся кольцом по краю;
/// под кружком — ник (DODGEPOINT-20).
class EntitiesComponent extends Component {
  final BattleView view;

  /// Ник и аватарка участников по profileId.
  final ParticipantProfiles profiles;

  /// Текущий угол камеры: аватарки и ники поворачиваются на него, чтобы стоять ровно.
  final double Function() cameraAngle;

  /// Текущий зум камеры: ник рисуется постоянного размера на экране.
  final double Function() zoom;

  /// Толщина цветного кольца вокруг аватарки — доля радиуса.
  static const double avatarRingWidth = 0.2;

  /// Боковой сдвиг точки прицеливания при aim = ±1 (параметр оружия на сервере).
  final double aimMaxOffset;

  double _time = 0;

  EntitiesComponent(
    this.view, {
    required this.profiles,
    required this.cameraAngle,
    required this.zoom,
    this.aimMaxOffset = 160,
  }) : super(priority: 1);

  final _avatarPainter = AvatarPainter();
  final _nicknamePainter = NicknamePainter();

  static const _myNickname = GamePalette.playerHeading;
  static const _nickname = Color(0xE6FFFFFF);
  static const _disconnectedNickname = Color(0x73FFFFFF);
  final _disconnectedShade = Paint()..color = GamePalette.background.withValues(alpha: 0.55);

  final _me = Paint()..color = GamePalette.player;
  final _heading = Paint()
    ..color = GamePalette.playerHeading
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  final _enemy = Paint()..color = GamePalette.enemy;
  final _disconnected = Paint()..color = GamePalette.enemy.withValues(alpha: 0.45);
  final _myShot = Paint()..color = GamePalette.playerShot;
  final _enemyShot = Paint()..color = GamePalette.enemyShot;
  final _pickup = Paint()..color = GamePalette.pickup;
  final _pickupCross = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  final _targetRing = Paint()
    ..color = GamePalette.target
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  final _aimLine = Paint()
    ..color = GamePalette.target.withValues(alpha: 0.6)
    ..strokeWidth = 2;
  final _aimDot = Paint()..color = GamePalette.target;

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final state = view.value;
    if (state == null) return;
    final now = DateTime.now();

    for (final pickup in state.pickups) {
      final p = _o(pickup.position);
      final r = pickup.radius * (1 + 0.12 * math.sin(_time * 5));
      canvas.drawCircle(p, r, _pickup);
      final arm = r * 0.55;
      canvas.drawLine(p.translate(-arm, 0), p.translate(arm, 0), _pickupCross);
      canvas.drawLine(p.translate(0, -arm), p.translate(0, arm), _pickupCross);
    }

    for (final p in state.participants) {
      if (!p.isActive || p.profileId == view.myId) continue;
      if (p.isInvulnerable(now) && (_time * 12).floor().isEven) continue;
      _renderParticipant(
        canvas,
        p,
        _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId)),
        p.connected ? _enemy : _disconnected,
        shaded: !p.connected,
        nicknameColor: p.connected ? _nickname : _disconnectedNickname,
      );
    }

    _renderTarget(canvas, now);

    for (final p in state.projectiles) {
      canvas.drawCircle(
        _o(view.extrapolate(p.position, p.velocity, now, key: p.id)),
        p.radius,
        p.ownerId == view.myId ? _myShot : _enemyShot,
      );
    }

    _renderMe(canvas, now);
  }

  void _renderTarget(Canvas canvas, DateTime now) {
    final target = view.target;
    final me = view.me;
    if (target == null || me == null || !target.isActive) return;

    final center = _o(view.extrapolate(target.position, target.velocity, now, key: target.profileId));
    final r = target.radius + 9;
    for (var i = 0; i < 4; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        _time * 2 + i * math.pi / 2,
        math.pi / 4,
        false,
        _targetRing,
      );
    }

    if (me.aim.x.abs() > 0.05) {
      // Сдвиг прицела — перпендикулярно линии «я → цель» (так считает сервер);
      // при цели вверху экрана это «влево/вправо».
      final dir = (target.position - me.position).normalized();
      final right = dir == Vec2.zero ? const Vec2(1, 0) : Vec2(-dir.y, dir.x);
      final aim = center + _o(right * (me.aim.x * aimMaxOffset));
      canvas.drawLine(center, aim, _aimLine);
      canvas.drawCircle(aim, 5, _aimDot);
    }
  }

  void _renderMe(Canvas canvas, DateTime now) {
    final me = view.me;
    if (me == null || !me.isActive) return;
    // Мигание во время неуязвимости.
    if (me.isInvulnerable(now) && (_time * 12).floor().isEven) return;

    final p = _o(view.extrapolate(me.position, me.velocity, now, key: me.profileId));
    _renderParticipant(canvas, me, p, _me, nicknameColor: _myNickname);

    final heading = me.velocity.lengthSquared > 1e-6 ? me.velocity.normalized() : const Vec2(0, -1);
    canvas.drawLine(p, p + Offset(heading.x, heading.y) * (me.radius * 0.9), _heading);
  }

  /// Кружок участника: цветной круг, аватарка поверх него и ник под ним
  /// (если профиль уже загружен).
  void _renderParticipant(
    Canvas canvas,
    BattleParticipant participant,
    Offset center,
    Paint color, {
    required Color nicknameColor,
    bool shaded = false,
  }) {
    canvas.drawCircle(center, participant.radius, color);

    final inner = participant.radius * (1 - avatarRingWidth);
    final painted = _avatarPainter.paint(
      canvas,
      profiles.avatarOf(participant.profileId),
      center,
      inner,
      cameraAngle(),
    );
    if (painted && shaded) canvas.drawCircle(center, inner, _disconnectedShade);

    _nicknamePainter.paint(
      canvas,
      profiles.nicknameOf(participant.profileId),
      center,
      participant.radius,
      cameraAngle(),
      zoom(),
      nicknameColor,
    );
  }
}
