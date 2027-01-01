import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/damage_marks.dart';
import 'package:front/features/game/presentation/elimination_marks.dart';
import 'package:front/features/game/presentation/flame/armor_art.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/shot_glow.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';
import 'package:front/features/game/presentation/flame/sword_art.dart';
import 'package:front/features/game/presentation/sword_rows_layout.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/flame/blade_art.dart';
import 'package:front/features/game/presentation/flame/zone_art.dart';
import 'package:front/features/game/presentation/flame/shield_art.dart';
import 'package:front/features/game/presentation/sight_cone.dart';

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

  /// Масштаб готовых картинок мечей и лутбоксов: камера отдаляется вместе с ростом игрока (TASK-194),
  /// а картинки не перерисовываются. Нет — [zoom].
  final double Function()? artZoom;

  /// Видимая часть мира: что за экраном, не рисуется (TASK-89, TASK-116).
  final Rect Function() visibleRect;

  /// Физических пикселей экрана в логическом.
  final double Function() pixelRatio;

  /// Что видит игрок (TASK-262): остальных бойцов и лутбоксов не видно. null — видно всё.
  final SightCone? Function() sight;

  /// Куда смотрят бойцы ближнего боя.
  final Gazes? gazes;

  static SightCone? _everything() => null;

  /// Толщина цветного кольца вокруг аватарки — доля радиуса.
  static const double avatarRingWidth = 0.2;

  /// Кольцо команды (TASK-277) втрое шире: часть внутрь, за счёт аватарки, часть наружу, за край кружка.
  static const double teamRingOut = 0.25;
  static const double teamRingIn = 0.35;

  /// Край кольца и край аватарки участника, ед.
  static double ringOuter(BattleParticipant p) => p.radius * (p.team > 0 ? 1 + teamRingOut : 1);
  static double ringInner(BattleParticipant p) => p.radius * (1 - (p.team > 0 ? teamRingIn : avatarRingWidth));

  /// Поворот выстрела при aim.x = ±1, радианы (параметр оружия на сервере, 45°).

  double _time = 0;

  EntitiesComponent(
    this.view, {
    required this.profiles,
    required this.cameraAngle,
    required this.zoom,
    this.artZoom,
    required this.visibleRect,
    required this.pixelRatio,
    this.sight = _everything,
    this.gazes,
  }) : super(priority: 1);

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
  final _team = Paint();

  /// Кольцо участника: свой или враг, в бою с базами (TASK-209) — цвет команды. Действует до следующего вызова.
  Paint _paintOf(BattleParticipant p) {
    if (p.team > 0) {
      return _team..color = GamePalette.team(p.team, view.side).withValues(alpha: p.connected ? 1 : 0.45);
    }
    if (p.profileId == view.myId) return _me;
    return p.connected ? _enemy : _disconnected;
  }

  final _myShot = Paint()..color = GamePalette.playerShot;
  final _enemyShot = Paint()..color = GamePalette.enemyShot;
  final _lootArt = LootArt();
  final _swordArt = SwordArt();

  /// Свободные дуги рядов у стен и колонн между кадрами (TASK-155).
  final _arcs = SwordArcsCache();
  final _smooth = SwordAngleSmoother();
  final _armorArt = ArmorArt();
  final _shieldGlow = Paint()
    ..shader = Gradient.radial(Offset.zero, 1, const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)], const [0, 0.6, 1]);
  /// Ровный цвет, без градиента: кольцо большое, градиент на нём дороже всех мечей вместе.
  final _boost = Paint()
    ..color = const Color(0x59FFFFFF)
    ..style = PaintingStyle.stroke;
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
    // Выход из боя видят все (TASK-160), выбывание — только зрители (TASK-99).
    _eliminations.observe(state, now);
    final cone = sight();
    if (cone != null) {
      canvas
        ..save()
        ..clipPath(Path()..addPolygon([for (final v in cone.outline) _o(v)], true));
    } else if (state.isMelee) {
      _renderGazes(canvas, state, screen, now);
    }

    _renderEliminations(canvas, screen, now, mine: cone == null ? null : false);
    _zoneArt.paintTraps(canvas, state, cone == null ? null : view.me, now, screen);

    _renderPickups(canvas, state, screen, now);

    // Наступивший на вспышку (TASK-290) виден и вне конуса; невидимый — только своим.
    final viewer = cone == null ? null : view.me;
    final revealed = <BattleParticipant>{
      if (viewer != null)
        for (final p in state.participants)
          if (BattleState.isRevealed(p)) p,
    };
    if (cone == null) _renderFighters(canvas, state, screen, now, state.participants);

    // Свечение усиленных — под мечами всех.
    for (final p in state.participants) {
      if (p.isActive && p.swords.isNotEmpty) _renderBoost(canvas, p, now, screen);
    }

    // Мечи (TASK-56) рядами (TASK-135) — и свои, и чужие, поверх участников.
    for (final p in state.participants) {
      if (!p.isActive || p.swords.isEmpty) continue;
      final position = view.extrapolate(p.position, p.velocity, now, key: p.profileId);
      final center = _o(position);
      if (!screen.inflate(p.swordReach + p.swordRadius).contains(center)) continue;
      _addSwords(p, position, center, state, now, screen);
    }
    _swordArt.flush(canvas);

    if (cone != null) {
      canvas.restore();
      _renderFighters(canvas, state, screen, now, [
        for (final p in state.participants)
          if (!revealed.contains(p) && (viewer == null || !BattleState.hides(p, viewer))) p,
      ], cone: cone);
      _renderFighters(canvas, state, screen, now, revealed);
      // Лежащий не видит ничего, кроме себя (TASK-273).
      _renderEliminations(canvas, screen, now, mine: true);
    }
    if (!state.isMelee) _renderTarget(canvas, now);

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

  static const double _ghost = 0.4;
  final _ghostPaint = Paint()..color = const Color.fromRGBO(0, 0, 0, _ghost);

  /// Невидимый (TASK-281) тем, кто его всё же видит, — полупрозрачный.
  void _ghosted(Canvas canvas, BattleParticipant p, Offset center, void Function() paint) {
    if (p.effect(BonusKind.invisibility) == null) return paint();
    canvas.saveLayer(Rect.fromCircle(center: center, radius: p.radius * 5 + NicknamePainter.screenMaxWidth / zoom()), _ghostPaint);
    paint();
    canvas.restore();
  }

  /// Рисует только то, что видно; [seen] null — всё.
  void _seen(Canvas canvas, Path? seen, void Function() paint) {
    if (seen == null) return paint();
    canvas
      ..save()
      ..clipPath(seen);
    paint();
    canvas.restore();
  }

  /// Все бойцы из [participants], кроме меня, выбывших и лежащих. [cone] — что видно: бойца закрывают другие, но не он сам (TASK-292).
  void _renderFighters(Canvas canvas, BattleState state, Rect screen, DateTime now, Iterable<BattleParticipant> participants, {SightCone? cone}) {
    final armed = <(BattleParticipant, Offset, Path?)>[];
    for (final p in participants) {
      if (!p.isActive || p.profileId == view.myId || state.isDown(p)) continue;
      if (p.isInvulnerable(now) && (_time * 12).floor().isEven) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      // Запас — на щит и ник под кружком.
      if (!screen.inflate(p.radius + NicknamePainter.screenMaxWidth / zoom()).contains(center)) continue;
      Path? seen;
      if (cone != null) {
        final at = Vec2(center.dx, center.dy);
        final own = cone.without(at, p.radius);
        // Запас — на нож и имя: они бывают видны и у того, чей кружок закрыт.
        if (!own.touches(at, p.radius) && !own.touches(at, p.radius * 2.5)) continue;
        seen = Path()..addPolygon([for (final v in own.outline) _o(v)], true);
      }
      void body() => _renderParticipant(
        canvas,
        p,
        center,
        _paintOf(p),
        shaded: !p.connected,
        nicknameColor: p.team > 0
            ? _paintOf(p).color
            : p.connected
                ? _nickname
                : _disconnectedNickname,
      );
      _seen(canvas, seen, () => _ghosted(canvas, p, center, body));
      if (state.isMelee) armed.add((p, center, seen));
    }
    // Руки с ножами (TASK-273) — поверх всех: выпад не прячется под тем, кого бьют.
    for (final (p, center, seen) in armed) {
      _seen(canvas, seen, () => _ghosted(canvas, p, center, () => _bladeArt.paint(canvas, p, center, _gazeOf(p), _time, _paintOf(p), glow: _hasteGlow(p))));
    }
  }

  /// Зрителю (TASK-262) — куда смотрит каждый.
  void _renderGazes(Canvas canvas, BattleState state, Rect screen, DateTime now) {
    for (final p in state.participants) {
      if (!p.isActive || state.isDown(p)) continue;
      final at = view.extrapolate(p.position, p.velocity, now, key: p.profileId);
      if (!screen.inflate(_gazeLength).contains(_o(at))) continue;
      final cone = SightCone.of(state, p, at, _gazeOf(p), _gazeLength, angle: gazes?.angleOf(p), near: 0, place: (o) => view.extrapolate(o.position, o.velocity, now, key: o.profileId));
      canvas.drawPath(Path()..addPolygon([for (final v in cone.outline) _o(v)], true), _gaze..color = _paintOf(p).color.withValues(alpha: 0.14));
    }
  }

  static const double _gazeLength = 260;
  final _gaze = Paint();
  final _bladeArt = BladeArt();
  final _zoneArt = ZoneArt();
  final _shieldArt = ShieldArt();

  /// Свечение клинка по числу «скоростей» (TASK-297): цвета — как у щита.
  Color? _hasteGlow(BattleParticipant p) {
    final state = view.value;
    final count = state == null ? 0 : state.hastesOf(p);
    return count > 0 ? LootArt.rankColor(count, state!.hasteGlow) : null;
  }

  double _gazeOf(BattleParticipant p) => gazes?.of(p) ?? p.armorAngle;

  /// Лутбоксы — только те, что на экране (TASK-89): на большой арене их больше тысячи.
  void _renderPickups(Canvas canvas, BattleState state, Rect screen, DateTime now) {
    final visible = <(BattlePickup, Offset)>[];

    // Сначала отсев по месту из снимка (TASK-131): на большой арене их больше тысячи.
    final near = screen.inflate(200);
    final cone = sight();
    final me = view.me;

    for (final pickup in state.pickups) {
      if (!near.contains(_o(pickup.position)) || !pickup.isFor(me)) continue;
      var place = view.extrapolate(pickup.position, pickup.velocity, now, key: pickup.id);
      // Летящий и притянутый магнитом — не сквозь стены (TASK-271).
      if (pickup.velocity.lengthSquared > 0) place = state.outOfWalls(place, pickup.radius);
      final at = _o(place);

      if (cone != null && !cone.touches(Vec2(at.dx, at.dy), pickup.radius)) continue;
      if (screen.inflate(pickup.radius * LootArt.reach(pickup.count)).contains(at)) visible.add((pickup, at));
    }

    _lootArt.paint(canvas, visible, _time, angle: cameraAngle(), scale: (artZoom ?? zoom)() * pixelRatio(), swordsman: (view.me ?? state.participants.firstOrNull)?.isSwordsman ?? false);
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
      if (p == null || state.isDown(p)) continue;
      final center = _o(view.extrapolate(p.position, p.velocity, now, key: p.profileId));
      if (sight() case final cone? when p.profileId != view.myId) {
        final me = view.me;
        if (me != null && BattleState.hides(p, me)) continue;
        final at = Vec2(center.dx, center.dy);
        if (!BattleState.isRevealed(p) && !cone.without(at, p.radius).touches(at, p.radius)) continue;
      }
      final radius = p.radius * 1.15;
      if (!screen.inflate(radius).contains(center)) continue;
      canvas.drawCircle(center, radius, _flash..color = _flashColor.withValues(alpha: 0.85 * (1 - mark.progress(now))));
    }
  }

  static const _flashColor = Color(0xFFFF1744);
  final _flash = Paint();

  /// Разрезанный кружок (TASK-99): половины разъезжаются от разреза, поворачиваются и гаснут.
  /// [mine] — только свой, только чужие; null — все.
  void _renderEliminations(Canvas canvas, Rect screen, DateTime now, {bool? mine}) {
    for (final mark in _eliminations.active(now)) {
      final p = mark.participant;
      if (mine != null && mine != (p.profileId == view.myId)) continue;
      if (!screen.inflate(p.radius * 3).contains(_o(p.position))) continue;
      final t = mark.progress(now);
      if (mark.left) {
        _renderLeave(canvas, p, t);
        continue;
      }
      final ease = 1 - (1 - t) * (1 - t);
      // Лежащий (TASK-273) не гаснет: половины рядом, тусклее живого, нож отлетел в сторону.
      final apart = p.radius * (mark.lying ? 0.3 : 1.4) * ease;
      final opacity = mark.lying ? (1 - 0.4 * t) * mark.presence(now) : 1 - t * t;
      final bounds = Rect.fromCircle(center: Offset.zero, radius: p.radius * 3);
      final fade = Paint()..color = Color.fromRGBO(255, 255, 255, opacity);
      final outer = ringOuter(p);
      final half = Rect.fromLTRB(-outer, 0, outer, outer);

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.saveLayer(bounds, fade);
      if (mark.lying) _renderDroppedKnife(canvas, p, ease);
      for (final side in const [1.0, -1.0]) {
        canvas.save();
        canvas.rotate(mark.cut + (side < 0 ? math.pi : 0));
        canvas.translate(0, apart);
        canvas.rotate(side * t * 0.7);
        canvas.clipRect(half);
        canvas.drawCircle(Offset.zero, outer, _paintOf(p));
        // Аватарка стоит ровно относительно экрана, как у живого участника; повороты половины — поверх.
        _avatarPainter.paint(
          canvas,
          profiles.avatarOf(p.profileId),
          Offset.zero,
          ringInner(p),
          cameraAngle() - mark.cut - (side < 0 ? math.pi : 0),
        );
        canvas.drawLine(Offset(-outer, 0), Offset(outer, 0), _cutEdge);
        canvas.restore();
      }
      canvas.restore();
      canvas.restore();
    }
  }

  /// Рука с ножом убитого (TASK-273): отлетает вбок и ложится; [t] — 0..1.
  void _renderDroppedKnife(Canvas canvas, BattleParticipant p, double t) {
    const rest = BladeArt.rest;
    final reach = p.radius * (rest.reach + 0.45 * t);

    canvas
      ..save()
      ..rotate(p.armorAngle + rest.angle)
      ..translate(reach, 0)
      ..rotate(-rest.angle + 2.6 * t);
    _bladeArt.paintKnife(canvas, p.radius, _paintOf(p), grow: BladeArt.growth(p.power), glow: _hasteGlow(p));
    canvas.restore();
  }

  /// Вышел из боя (TASK-160): кружок с аватаркой сжимается и гаснет на месте.
  void _renderLeave(Canvas canvas, BattleParticipant p, double t) {
    final ease = 1 - (1 - t) * (1 - t);
    final scale = 1 - ease;
    if (scale <= 0) return;
    final bounds = Rect.fromCircle(center: Offset.zero, radius: p.radius * 1.4);

    canvas
      ..save()
      ..translate(p.position.x, p.position.y)
      ..scale(scale)
      ..saveLayer(bounds, Paint()..color = Color.fromRGBO(255, 255, 255, 1 - ease))
      ..drawCircle(Offset.zero, ringOuter(p), _paintOf(p));
    _avatarPainter.paint(canvas, profiles.avatarOf(p.profileId), Offset.zero, ringInner(p), cameraAngle());
    canvas
      ..restore()
      ..restore();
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

  /// Снаряд — шарик со следом: он быстрый (TASK-239), без следа между кадрами его не видно.
  /// Усиленный светится по урону ([ShotGlow]).
  void _renderProjectile(Canvas canvas, BattleProjectile p, Offset center) {
    final paint = p.ownerId == view.myId ? _myShot : _enemyShot;
    final speed = p.velocity.length;
    final dir = speed > 1e-6 ? Offset(p.velocity.x / speed, p.velocity.y / speed) : const Offset(0, -1);

    ShotGlow.ball(canvas, center, p.radius, p.damage);
    canvas.drawLine(center - dir * p.radius * 3, center, _trail(paint.color, p.radius));
    canvas.drawCircle(center, p.radius, paint);
  }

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

    ShotGlow.beam(canvas, from, to, beam.width, beam.damage, fade);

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

  /// Ряды мечей (TASK-135) вокруг владельца в [center] ([position] — в мире): угол ряда
  /// со снимка, довёрнутый на время от снимка. Мечи ряда поровну по кругу, у стены — по
  /// свободным дугам туда и обратно, как на сервере. Меч ряда меньше первого во столько
  /// раз, во сколько короче; раненые — первые по счётчику ряда (красноватые).
  /// Мечи за краем экрана [screen] не рисуются (TASK-155).
  /// Усиление (TASK-236): светится вся область рядов — одно кольцо на участника, сколько бы ни было мечей.
  void _renderBoost(Canvas canvas, BattleParticipant owner, DateTime now, Rect screen) {
    if ((owner.effect(BonusKind.weaponBoost)?.remaining(now) ?? 0) <= 0) return;
    final rows = owner.swords.where((row) => row.count > 0);
    if (rows.isEmpty) return;
    final from = rows.first.hilt;
    final to = rows.last.hilt + rows.last.length;
    final center = _o(view.extrapolate(owner.position, owner.velocity, now, key: owner.profileId));
    if (!Rect.fromCircle(center: center, radius: to).overlaps(screen)) return;
    canvas.drawCircle(center, (from + to) / 2, _boost..strokeWidth = to - from);
  }

  void _addSwords(BattleParticipant owner, Vec2 position, Offset center, BattleState state, DateTime now, Rect screen) {
    final r = owner.swordRadius;
    if (r <= 0) return;
    final age = view.spinAge(now);
    final power = HandPower.of(owner.skin, view.me);
    final scale = (artZoom ?? zoom)() * pixelRatio();
    final base = state.swordLength;
    final extra = math.max(0.0, base - r * 2);
    final mapCenter = Vec2(state.mapWidth / 2, state.mapHeight / 2);
    final whole = screen.contains(center - Offset(owner.swordReach, owner.swordReach)) &&
        screen.contains(center + Offset(owner.swordReach, owner.swordReach));

    for (var index = 0; index < owner.swords.length; index++) {
      final row = owner.swords[index];
      if (row.count <= 0) continue;
      final half = math.min(r, row.length / 2);
      final from = row.hilt + half;
      final to = row.hilt + row.length - half;
      final phase = row.phase + row.spin * age;
      final size = base > 0 ? row.length / base : 1.0;
      final orbit = row.hilt + r * size;
      // Запас на клинок за точкой меча: рукоять к центру, острие наружу.
      final margin = row.length + r;

      final arcs = _arcs.of(owner.profileId, index, position, from, to, r,
          center: mapCenter, wall: state.wallRadius, column: state.columnRadius, columns: state.columns);

      // Угол — от снимка, и между снимками меч зашёл бы в стену (TASK-271).
      void putAt(int i, double angle, void Function(int, double, double) put) {
        final free = SwordRowsLayout.outOfWall(angle, arcs);
        if (free != null) put(i, math.cos(free), math.sin(free));
      }

      void put(int i, double cos, double sin) {
        final at = center + Offset(cos * orbit, sin * orbit);
        if (!whole && !screen.inflate(margin).contains(at)) return;
        _swordArt.addDirected(at, cos, sin, r,
            skin: owner.skin, power: power, extra: extra, size: size, wounded: i < row.wounded, scale: scale);
      }

      final key = '${owner.profileId}:$index';

      // Сервер прислал углы мечей (TASK-169): меч идёт со своей скоростью от угла снимка;
      // поправка нового снимка — плавно (SwordAngleSmoother).
      if (row.angles.length == row.count) {
        final target = [for (var i = 0; i < row.count; i++) row.angles[i] + row.velocities[i] * age];
        final angles = _smooth.apply(key, target, row.spin, now, velocities: row.velocities);
        for (var i = 0; i < angles.length; i++) {
          putAt(i, angles[i], put);
        }
        continue;
      }

      final uniform = arcs == null;

      if (uniform && !_smooth.has(key)) {
        // Поровну по кругу (TASK-155): направление следующего меча — поворот предыдущего на шаг.
        final step = 2 * math.pi / row.count;
        final stepCos = math.cos(step);
        final stepSin = math.sin(step);
        var cos = math.cos(phase);
        var sin = math.sin(phase);

        for (var i = 0; i < row.count; i++) {
          put(i, cos, sin);
          final next = cos * stepCos - sin * stepSin;
          sin = sin * stepCos + cos * stepSin;
          cos = next;
        }
        continue;
      }

      // У стены и сразу после неё — со сглаживанием скачков (TASK-167).
      final angles = _smooth.apply(key, SwordRowsLayout.angles(row.count, phase, arcs), row.spin, now, uniform: uniform);
      for (var i = 0; i < angles.length; i++) {
        putAt(i, angles[i], put);
      }
    }
  }

  void _renderMe(Canvas canvas, DateTime now) {
    final me = view.me;
    if (me == null || !me.isActive || view.value!.isDown(me)) return;
    // Мигание во время неуязвимости.
    if (me.isInvulnerable(now) && (_time * 12).floor().isEven) return;

    final p = _o(
      view.extrapolate(me.position, me.velocity, now, key: me.profileId),
    );
    _ghosted(canvas, me, p, () => _paintMe(canvas, me, p));
  }

  void _paintMe(Canvas canvas, BattleParticipant me, Offset p) {
    _renderParticipant(
      canvas,
      me,
      p,
      _paintOf(me),
      nicknameColor: me.team > 0 ? _paintOf(me).color : _myNickname,
    );

    if (view.value!.isMelee) {
      _bladeArt.paint(canvas, me, p, _gazeOf(me), _time, _paintOf(me), glow: _hasteGlow(me));
      return;
    }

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
    final shield = participant.effect(BonusKind.shield);
    final shielded = shield != null && shield.remaining(DateTime.now()) > 0;

    if (participant.effect(BonusKind.reveal) case final reveal?) _zoneArt.paintRevealed(canvas, center, ringOuter(participant), reveal, DateTime.now());

    // Щиты в ближнем бою (TASK-291): сколько их — видно по свечению.
    final state = view.value;
    if (shielded && state != null && state.isMelee) {
      _shieldArt.paint(canvas, center, ringOuter(participant), shield.charges, state.shieldGlow, _time);
    } else if (shielded && participant.isSwordsman) {
      // Щит мечника — неуязвимость (TASK-236): белое свечение вокруг кружка.
      final reach = participant.radius * (1.75 + 0.1 * math.sin(_time * 6));
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(reach)
        ..drawCircle(Offset.zero, 1, _shieldGlow)
        ..restore();
    }

    canvas.drawCircle(center, ringOuter(participant), color);

    _armorArt.paint(canvas, participant, center, _time, shielded: shielded);

    final inner = ringInner(participant);
    final painted = _avatarPainter.paint(
      canvas,
      profiles.avatarOf(participant.profileId),
      center,
      inner,
      cameraAngle(),
    );
    if (painted && shaded) canvas.drawCircle(center, inner, _disconnectedShade);
    if (participant.effect(BonusKind.trap) case final trap?) _zoneArt.paintCaught(canvas, center, ringOuter(participant), trap, DateTime.now(), _time);

    _nicknamePainter.paint(
      canvas,
      profiles.nicknameOf(participant.profileId),
      center,
      ringOuter(participant),
      cameraAngle(),
      zoom(),
      nicknameColor,
    );
  }
}
