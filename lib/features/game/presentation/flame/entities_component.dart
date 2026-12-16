import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/damage_marks.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/flame/damage_painter.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

Offset _o(Vec2 v) => Offset(v.x, v.y);

/// Рисует объекты последнего снимка битвы: участников, снаряды (вид — по
/// паттерну оружия), лучи лазеров, лутбоксы с видимым содержимым (LootArt,
/// DODGEPOINT-38), выбранную цель, направление выстрела и щит. Если у участника есть аватарка,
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

  /// Поворот выстрела при aim.x = ±1, радианы (параметр оружия на сервере, 45°).

  /// Скорость вращения мечей, рад/с, и залипание к стику — как на сервере (TASK-56).
  final double swordSpin;
  final double swordSticky;

  double _time = 0;

  EntitiesComponent(
    this.view, {
    required this.profiles,
    required this.cameraAngle,
    required this.zoom,
    this.swordSpin = 2 * math.pi,
    this.swordSticky = 0.75,
  }) : super(priority: 1);

  final _avatarPainter = AvatarPainter();
  final _damageMarks = DamageMarks();
  final _damagePainter = DamagePainter();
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
  final _lootArt = LootArt();
  final _shield = Paint()
    ..color = BonusVisuals.bonus(BonusKind.shield)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  final _targetRing = Paint()
    ..color = GamePalette.target
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final state = view.value;
    if (state == null) return;
    final now = DateTime.now();
    _damageMarks.observe(state, now);

    for (final pickup in state.pickups) {
      final p = _o(view.extrapolate(pickup.position, pickup.velocity, now, key: pickup.id));
      _lootArt.paint(canvas, p, pickup.radius, pickup, _time, angle: cameraAngle());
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

    // Мечи (TASK-56) — и свои, и чужие, поверх участников.
    for (final p in state.participants) {
      if (!p.isActive || p.swords.isEmpty) continue;
      _renderSwords(canvas, p, view.extrapolate(p.position, p.velocity, now, key: p.profileId), now);
    }

    _renderTarget(canvas, now);

    for (final beam in state.beams) {
      _renderBeam(canvas, beam, now);
    }

    for (final p in state.projectiles) {
      _renderProjectile(canvas, p, now);
    }

    _renderMe(canvas, now);
    _renderDamage(canvas, state, now);
  }

  /// Попадания (TASK-66): вспышка и «−N» на месте участника, поверх всего.
  void _renderDamage(Canvas canvas, BattleState state, DateTime now) {
    for (final mark in _damageMarks.active(now)) {
      final p = state.participant(mark.profileId);
      if (p == null) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      _damagePainter.paint(canvas, center, p.radius, mark.amount, mark.progress(now), cameraAngle(), zoom());
    }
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

  }

  /// Снаряд: ракета — вытянутый треугольник по ходу полёта с выхлопом; волна и
  /// спираль — с коротким следом; остальные — шарик.
  void _renderProjectile(Canvas canvas, BattleProjectile p, DateTime now) {
    final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.id));
    final paint = p.ownerId == view.myId ? _myShot : _enemyShot;
    final speed = p.velocity.length;
    final dir = speed > 1e-6 ? Offset(p.velocity.x / speed, p.velocity.y / speed) : const Offset(0, -1);

    switch (p.pattern) {
      case WeaponPattern.rocketSalvo:
        final side = Offset(-dir.dy, dir.dx);
        final nose = center + dir * p.radius * 1.8;
        final tail = center - dir * p.radius * 1.2;
        canvas.drawCircle(tail - dir * p.radius * 0.6, p.radius * (0.55 + 0.2 * math.sin(_time * 30)), _exhaust);
        canvas.drawPath(
          Path()
            ..moveTo(nose.dx, nose.dy)
            ..lineTo(tail.dx + side.dx * p.radius, tail.dy + side.dy * p.radius)
            ..lineTo(tail.dx - side.dx * p.radius, tail.dy - side.dy * p.radius)
            ..close(),
          paint,
        );
      case WeaponPattern.wave || WeaponPattern.spiral:
        canvas.drawLine(center - dir * p.radius * 3, center, _trail(paint.color, p.radius));
        canvas.drawCircle(center, p.radius, paint);
      default:
        canvas.drawCircle(center, p.radius, paint);
    }
  }

  final _exhaust = Paint()..color = const Color(0xCCFFB74D);

  Paint _trail(Color color, double radius) => Paint()
    ..color = color.withValues(alpha: 0.4)
    ..strokeWidth = radius * 1.4
    ..strokeCap = StrokeCap.round;

  /// Луч лазера: широкое свечение, яркая сердцевина; гаснет к концу.
  void _renderBeam(Canvas canvas, BattleBeam beam, DateTime now) {
    final left = beam.until.difference(now).inMilliseconds;
    if (left <= 0) return;
    final fade = (left / 150).clamp(0.0, 1.0);
    final color = beam.ownerId == view.myId ? GamePalette.playerShot : GamePalette.enemyShot;
    final from = _o(beam.from);
    final to = _o(beam.to);
    final flicker = 1 + 0.15 * math.sin(_time * 40);

    canvas.drawLine(from, to, Paint()
      ..color = color.withValues(alpha: 0.25 * fade)
      ..strokeWidth = beam.width * 3 * flicker
      ..strokeCap = StrokeCap.round);
    canvas.drawLine(from, to, Paint()
      ..color = color.withValues(alpha: 0.8 * fade)
      ..strokeWidth = beam.width
      ..strokeCap = StrokeCap.round);
    canvas.drawLine(from, to, Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: fade)
      ..strokeWidth = beam.width * 0.35
      ..strokeCap = StrokeCap.round);
  }

  /// Мечи вокруг владельца в [center]: угол со снимка, довёрнутый на время от снимка
  /// с той же скоростью, что на сервере (1 оборот в секунду, залипание к стику ×0,75).
  /// Клинок — по радиусу от владельца; цвет — от серебра (цел) к красному (ранен).
  void _renderSwords(Canvas canvas, BattleParticipant owner, Vec2 center, DateTime now) {
    final age = view.snapshotAge(now).clamp(0.0, 0.15);
    final stick = owner.fireDirection;
    final strength = math.min(1.0, stick.length);
    final heading = math.atan2(stick.y, stick.x);

    for (final sword in owner.swords) {
      final orbit = (sword.position - owner.position).length;
      final slow = strength > 0 ? swordSticky * strength * math.cos(sword.angle - heading) : 0.0;
      final angle = sword.angle + swordSpin * (1 - slow) * age;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final at = _o(center) + dir * orbit;
      final r = sword.radius;
      final color = Color.lerp(const Color(0xFFFF5252), const Color(0xFFE0F2F1), sword.healthRatio)!;
      final blade = Paint()
        ..color = color
        ..strokeWidth = math.max(2.5, r * 0.45)
        ..strokeCap = StrokeCap.round;
      final guard = Paint()
        ..color = const Color(0xFFFFC94D)
        ..strokeWidth = math.max(2, r * 0.3)
        ..strokeCap = StrokeCap.round;
      final side = Offset(-dir.dy, dir.dx);
      final hilt = at - dir * r * 1.1;

      canvas.drawLine(hilt, at + dir * r * 1.3, blade);
      canvas.drawLine(hilt - side * r * 0.6, hilt + side * r * 0.6, guard);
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

    final shield = participant.effect(BonusKind.shield);
    if (shield != null && shield.remaining(DateTime.now()) > 0) {
      canvas.drawCircle(center, participant.radius + 5 + math.sin(_time * 6), _shield);
    }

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
