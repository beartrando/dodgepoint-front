import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/damage_marks.dart';
import 'package:front/features/game/presentation/elimination_marks.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';
import 'package:front/features/game/presentation/flame/sword_art.dart';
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

  /// Видимая часть мира: что за экраном, не рисуется (TASK-89, TASK-116).
  final Rect Function() visibleRect;

  /// Физических пикселей экрана в логическом.
  final double Function() pixelRatio;

  /// Толщина цветного кольца вокруг аватарки — доля радиуса.
  static const double avatarRingWidth = 0.2;

  /// Поворот выстрела при aim.x = ±1, радианы (параметр оружия на сервере, 45°).

  /// Сколько клинков рисовать в одной секции мечей, остальные не рисуются (TASK-89).
  /// В широкой секции больше: по клинку на каждый её хитбокс (TASK-106).
  static const int swordsPerSection = 4;

  /// С какого числа мечей секция — стопка, как на сервере (BATTLE_SWORD_STACK_UP).
  static const int swordStack = 3;

  /// Углы клинков каждой секции — там же, где её хитбоксы на сервере (TASK-106,
  /// SwordArena.layout). Дуга секции — от середины промежутка до предыдущей секции до
  /// середины промежутка до следующей; стопка занимает из неё не больше n диаметров меча.
  /// Клинки стоят по дуге равномерно. [angles] — текущие углы секций.
  static List<List<double>> bladeAngles(
    List<BattleSwordSection> sections,
    List<double> angles, {
    required double orbit,
    required double radius,
  }) {
    const full = 2 * math.pi;
    final order = List.generate(sections.length, (i) => i)
      ..sort((a, b) => (angles[a] % full).compareTo(angles[b] % full));
    final result = List.filled(sections.length, const <double>[]);

    for (var k = 0; k < order.length; k++) {
      final i = order[k];
      final angle = angles[i];
      final count = sections[i].count;

      if (count < 2) {
        result[i] = [if (count == 1) angle];
        continue;
      }

      var width = full;
      var mid = angle;

      if (sections[i].arc > 0) {
        // У стены дугу задаёт сервер (TASK-131).
        width = sections[i].arc;
      } else if (order.length > 1) {
        final before = _gap(angles[order[(k - 1 + order.length) % order.length]], angle);
        final after = _gap(angle, angles[order[(k + 1) % order.length]]);

        width = (before + after) / 2;
        mid = angle + (after - before) / 4;
      }

      final diameter = 2 * radius / orbit;
      final arc = count < swordStack ? width : math.min(count * diameter, width);
      final hitboxes = (arc / diameter - 1e-9).ceil();
      final shown = math.min(count, math.max(swordsPerSection, hitboxes));

      result[i] = [for (var b = 0; b < shown; b++) mid + (b - (shown - 1) / 2) * arc / shown];
    }

    return result;
  }

  /// Угол от [from] до [to] по ходу вращения; совпали — полный круг, как на сервере.
  static double _gap(double from, double to) {
    final gap = (to - from) % (2 * math.pi);

    return gap == 0 ? 2 * math.pi : gap;
  }

  /// Скорость вращения мечей, рад/с (нет — из снимка, TASK-124), и залипание к стику — как на сервере (TASK-56).
  final double? swordSpin;
  final double swordSticky;

  double _time = 0;

  EntitiesComponent(
    this.view, {
    required this.profiles,
    required this.cameraAngle,
    required this.zoom,
    required this.visibleRect,
    required this.pixelRatio,
    this.swordSpin,
    this.swordSticky = 0.75,
    this.showEliminations = false,
  }) : super(priority: 1);

  /// Разваливающийся кружок на месте выбывания (TASK-99) — у зрителя.
  final bool showEliminations;

  final _eliminations = EliminationMarks();

  final _avatarPainter = AvatarPainter();
  final _damageMarks = DamageMarks();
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
  final _swordArt = SwordArt();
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
    final screen = visibleRect();
    _damageMarks.observe(state, now);
    if (showEliminations) {
      _eliminations.observe(state, now);
      _renderEliminations(canvas, screen, now);
    }

    _renderPickups(canvas, state, screen, now);

    for (final p in state.participants) {
      if (!p.isActive || p.profileId == view.myId) continue;
      if (p.isInvulnerable(now) && (_time * 12).floor().isEven) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      // Запас — на щит и ник под кружком.
      if (!screen.inflate(p.radius + NicknamePainter.screenMaxWidth / zoom()).contains(center)) continue;
      _renderParticipant(
        canvas,
        p,
        center,
        p.connected ? _enemy : _disconnected,
        shaded: !p.connected,
        nicknameColor: p.connected ? _nickname : _disconnectedNickname,
      );
    }

    // Мечи (TASK-56) — и свои, и чужие, поверх участников.
    for (final p in state.participants) {
      if (!p.isActive || p.swords.isEmpty) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      final extra = math.max(0.0, state.swordLength - p.swordRadius * 2);
      if (!screen.inflate(p.swordOrbit + p.swordRadius * 2 + extra).contains(center)) continue;
      _addSwords(p, center, now, extra: extra, spin: swordSpin ?? state.swordSpin);
    }
    _swordArt.flush(canvas);

    _renderTarget(canvas, now);

    for (final beam in state.beams) {
      if (!Rect.fromPoints(_o(beam.from), _o(beam.to)).inflate(beam.width * 2).overlaps(screen)) continue;
      _renderBeam(canvas, beam, now);
    }

    for (final p in state.projectiles) {
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.id));
      // Запас — на след и выхлоп.
      if (!screen.inflate(p.radius * 4).contains(center)) continue;
      _renderProjectile(canvas, p, center);
    }

    _renderMe(canvas, now);
    _renderDamage(canvas, state, screen, now);
  }

  /// Лутбоксы — только те, что на экране (TASK-89): на большой арене их больше тысячи.
  void _renderPickups(Canvas canvas, BattleState state, Rect screen, DateTime now) {
    final visible = <(BattlePickup, Offset)>[];

    // Сначала отсев по месту из снимка (TASK-131): на большой арене их больше тысячи.
    final near = screen.inflate(200);

    for (final pickup in state.pickups) {
      if (!near.contains(_o(pickup.position))) continue;
      final at = _o(view.extrapolate(pickup.position, pickup.velocity, now, key: pickup.id));

      if (screen.inflate(pickup.radius * LootArt.extent).contains(at)) visible.add((pickup, at));
    }

    _lootArt.paint(canvas, visible, _time, angle: cameraAngle(), scale: zoom() * pixelRatio());
  }

  @override
  void onRemove() {
    _lootArt.dispose();
    _swordArt.dispose();
    super.onRemove();
  }

  /// Попадания (TASK-116): раненый на миг краснеет, поверх всего.
  void _renderDamage(Canvas canvas, BattleState state, Rect screen, DateTime now) {
    for (final mark in _damageMarks.active(now)) {
      final p = state.participant(mark.profileId);
      if (p == null) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      final radius = p.radius * 1.15;
      if (!screen.inflate(radius).contains(center)) continue;
      canvas.drawCircle(center, radius, _flash..color = _flashColor.withValues(alpha: 0.85 * (1 - mark.progress(now))));
    }
  }

  static const _flashColor = Color(0xFFFF1744);
  final _flash = Paint();

  /// Разрезанный кружок (TASK-99): половины разъезжаются от разреза, поворачиваются и гаснут.
  void _renderEliminations(Canvas canvas, Rect screen, DateTime now) {
    for (final mark in _eliminations.active(now)) {
      final p = mark.participant;
      if (!screen.inflate(p.radius * 3).contains(_o(p.position))) continue;
      final t = mark.progress(now);
      final apart = p.radius * 1.4 * (1 - (1 - t) * (1 - t));
      final bounds = Rect.fromCircle(center: Offset.zero, radius: p.radius * 3);
      final fade = Paint()..color = Color.fromRGBO(255, 255, 255, 1 - t * t);
      final half = Rect.fromLTRB(-p.radius, 0, p.radius, p.radius);

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.saveLayer(bounds, fade);
      for (final side in const [1.0, -1.0]) {
        canvas.save();
        canvas.rotate(mark.cut + (side < 0 ? math.pi : 0));
        canvas.translate(0, apart);
        canvas.rotate(side * t * 0.7);
        canvas.clipRect(half);
        canvas.drawCircle(Offset.zero, p.radius, p.profileId == view.myId ? _me : _enemy);
        // Аватарка стоит ровно относительно экрана, как у живого участника; повороты половины — поверх.
        _avatarPainter.paint(
          canvas,
          profiles.avatarOf(p.profileId),
          Offset.zero,
          p.radius * (1 - avatarRingWidth),
          cameraAngle() - mark.cut - (side < 0 ? math.pi : 0),
        );
        canvas.drawLine(Offset(-p.radius, 0), Offset(p.radius, 0), _cutEdge);
        canvas.restore();
      }
      canvas.restore();
      canvas.restore();
    }
  }

  final _cutEdge = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = 3;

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
  void _renderProjectile(Canvas canvas, BattleProjectile p, Offset center) {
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

    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color.withValues(alpha: 0.25 * fade)
        ..strokeWidth = beam.width * 3 * flicker
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color.withValues(alpha: 0.8 * fade)
        ..strokeWidth = beam.width
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: fade)
        ..strokeWidth = beam.width * 0.35
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Секции мечей (TASK-89) вокруг владельца в [center]: угол со снимка, довёрнутый
  /// на время от снимка с той же скоростью [spin], что на сервере (залипание к стику ×0,75).
  /// [extra] — насколько клинок длиннее двух радиусов меча (TASK-124). Клинки стоят по всей ширине секции ([bladeAngles]),
  /// из них раненых — по счётчику секции (красноватые). Клинок — по радиусу от владельца.
  void _addSwords(
    BattleParticipant owner,
    Offset center,
    DateTime now, {
    required double extra,
    required double spin,
  }) {
    final age = view.snapshotAge(now).clamp(0.0, 0.15);
    final stick = owner.fireDirection;
    final strength = math.min(1.0, stick.length);
    final heading = math.atan2(stick.y, stick.x);
    final orbit = owner.swordOrbit;
    final r = owner.swordRadius;
    if (orbit <= 0 || r <= 0) return;
    final scale = zoom() * pixelRatio();

    final angles = [
      for (final section in owner.swords)
        section.angle +
            (section.reversed ? -spin : spin) *
                (1 - (strength > 0 ? swordSticky * strength * math.cos(section.angle - heading) : 0.0)) * age,
    ];
    final blades = bladeAngles(owner.swords, angles, orbit: orbit, radius: r);

    for (var s = 0; s < blades.length; s++) {
      final hurt = owner.swords[s].wounded;

      for (var i = 0; i < blades[s].length; i++) {
        final angle = blades[s][i];
        final at = center + Offset(math.cos(angle), math.sin(angle)) * orbit;

        _swordArt.add(at, angle, r, skin: owner.skin, extra: extra, wounded: i < hurt, scale: scale);
      }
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
