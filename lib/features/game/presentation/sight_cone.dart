import 'dart:math' as math;
import 'dart:typed_data';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Что видит боец в бою с конусом обзора (TASK-262): сектор перед ним и круг вокруг (TASK-307), за колоннами и
/// другими бойцами (TASK-292) — тень.
class SightCone {
  final Vec2 from;

  /// Куда смотрит и половина конуса, рад.
  final double facing;
  final double half;

  /// Докуда считать, ед: до края экрана.
  final double reach;

  /// Круг, в котором видно и за спиной, ед; 0 — его нет.
  final double near;
  final List<BattleColumn> columns;

  /// Бойцы на пути взгляда: сами видны, за ними — тень.
  final List<BattleColumn> bodies;

  SightCone({required this.from, required this.facing, required double angle, required this.reach, this.near = 0, required Iterable<BattleColumn> columns, Iterable<BattleColumn> bodies = const []})
    : half = angle / 2,
      bodies = [
        for (final b in bodies)
          if ((b.center - from).length < reach + b.radius) b,
      ],
      columns = [
        for (final c in columns)
          if ((c.center - from).length < reach + c.radius) c,
      ];

  SightCone._({required this.from, required this.facing, required this.half, required this.reach, required this.near, required this.columns, required this.bodies});

  /// Конус бойца [p], стоящего в [at] и глядящего на [facing]; лежащий не видит ничего.
  /// [angle] — конус, градусы; нет — по снимку. [place] — где показаны остальные; нет — по снимку.
  /// Лежащий и невидимый не закрывают: тень выдала бы невидимого.
  /// [near] — круг видимости; нет — по снимку.
  factory SightCone.of(BattleState state, BattleParticipant p, Vec2 at, double facing, double reach, {double? angle, double? near, Vec2 Function(BattleParticipant)? place}) => SightCone(
    from: at,
    facing: facing,
    angle: state.isDown(p) ? 0 : (angle ?? state.viewAngleOf(p)) * math.pi / 180,
    reach: reach,
    near: state.isDown(p) ? 0 : near ?? state.nearOf(p),
    columns: [
      if (state.columnRadius > 0) BattleColumn(Vec2(state.mapWidth / 2, state.mapHeight / 2), state.columnRadius),
      ...state.columns,
    ],
    bodies: [
      for (final other in state.participants)
        if (other.profileId != p.profileId && other.isActive && !state.isDown(other) && other.effect(BonusKind.invisibility) == null)
          BattleColumn(place?.call(other) ?? other.position, other.radius),
    ],
  );

  bool get isBlind => half <= 0 && near <= 0;

  /// То же для бойца радиуса [radius], стоящего в [at]: сам себя — нож, имя — он не закрывает, а вошёл в круг
  /// краем — виден целиком.
  SightCone without(Vec2 at, double radius) {
    final distance = (at - from).length;
    final wide = near > 0 && distance - radius <= near ? math.max(near, distance + radius * 3) : near;
    final others = [
      for (final b in bodies)
        if ((b.center - at).length > b.radius / 2) b,
    ];
    final cone = SightCone._(from: from, facing: facing, half: half, reach: reach, near: wide, columns: columns, bodies: others);
    // Край тот же, кроме лучей, которые закрывал он сам: считать заново только их (TASK-314).
    if (wide == near) cone._whole = this;

    return cone;
  }

  /// Тот же взгляд, но с бойцами, которых здесь нет: его лучи уже посчитаны.
  SightCone? _whole;

  static double signed(double angle) => math.atan2(math.sin(angle), math.cos(angle));

  bool contains(Vec2 point) {
    if (isBlind) return false;
    final way = point - from;
    final distance = way.length;
    if (distance < 1e-9) return true;
    return (distance <= near || distance <= reach && signed(math.atan2(way.y, way.x) - facing).abs() <= half) && _cast(way * (1 / distance), distance) >= distance;
  }

  /// Виден ли хотя бы край круга.
  bool touches(Vec2 center, double radius) {
    if (contains(center)) return true;
    final way = center - from;
    final distance = way.length;
    if (distance < 1e-9) return !isBlind;
    if (near > 0 && distance - radius <= near && contains(from + way * (math.max(0, distance - radius - 1e-6) / distance))) return true;
    final side = Vec2(-way.y, way.x) * (radius * 0.9 / distance);
    return contains(center + side) || contains(center - side);
  }

  /// Край видимого, начиная с самого бойца; пусто — не видит ничего.
  late final List<Vec2> outline = [
    if (!isBlind) ...[
      if (_around.isEmpty) from,
      ..._forward.ends(from),
      ..._around.ends(from),
    ],
  ];

  _Rays get _forward => _rays.$1;
  _Rays get _around => _rays.$2;

  /// Лучи вперёд, до [reach], и вокруг, до [near].
  late final (_Rays, _Rays) _rays = switch (_whole) {
    null => _cover(),
    final whole => (_uncover(whole._forward, whole), _uncover(whole._around, whole)),
  };

  /// Лучи [rays] взгляда [whole] без бойцов, которых здесь нет.
  _Rays _uncover(_Rays rays, SightCone whole) {
    final gone = [
      for (final b in whole.bodies)
        if (!bodies.contains(b)) b,
    ];
    if (gone.isEmpty || rays.isEmpty) return rays;
    final result = rays.copy();
    for (final b in gone) {
      result.across(b.center - from, b.radius, (i) => result.lengths[i] = _cast(Vec2(rays.cos[i], rays.sin[i]), rays.limit));
    }
    return result;
  }

  (_Rays, _Rays) _cover() {
    const steps = 32;
    // Конус и, если есть круг, остаток оборота вокруг бойца.
    final offsets = [if (half > 0) for (var i = 0; i <= steps; i++) -half + 2 * half * i / steps];
    final back = 2 * math.pi - 2 * half;
    final around = [if (near > 0 && back > 0) for (var i = 0; i <= steps; i++) half + back * i / steps];

    for (final c in columns.followedBy(bodies)) {
      final way = c.center - from;
      final distance = way.length;
      if (distance <= c.radius) continue;
      final middle = signed(math.atan2(way.y, way.x) - facing);
      final edge = math.asin(c.radius / distance);
      // Касательные — по обе стороны, между ними — изгиб колонны.
      for (final part in const [-1.001, -0.999, -0.95, -0.8, -0.5, 0.0, 0.5, 0.8, 0.95, 0.999, 1.001]) {
        final offset = middle + edge * part;
        final turn = signed(offset);
        if (turn.abs() < half) {
          offsets.add(turn);
        } else if (around.isNotEmpty) {
          around.add(turn < 0 ? turn + 2 * math.pi : turn);
        }
      }
    }
    offsets.sort();
    around.sort();

    return (_block(_Rays(offsets, facing, reach)), _block(_Rays(around, facing, near)));
  }

  /// Каждое препятствие проверяется только с лучами, которые в него попадают (TASK-314): лучей до тысячи, колонн сотня.
  _Rays _block(_Rays rays) {
    void block(BattleColumn c, {required bool body}) {
      final way = c.center - from;
      final squared = way.lengthSquared;
      if (math.sqrt(squared) - c.radius >= rays.limit) return;

      rays.across(way, c.radius, (i) {
        final along = way.x * rays.cos[i] + way.y * rays.sin[i];
        final chord = c.radius * c.radius - (squared - along * along);
        if (chord <= 0) return;
        final hit = body ? along + math.sqrt(chord) : along - math.sqrt(chord);
        if ((body ? along > 0 : hit >= 0) && hit < rays.lengths[i]) rays.lengths[i] = hit;
      });
    }

    for (final c in columns) {
      block(c, body: false);
    }
    for (final b in bodies) {
      block(b, body: true);
    }

    return rays;
  }

  /// Сколько проходит взгляд до ближайшей колонны или спины бойца, не дальше [limit].
  double _cast(Vec2 direction, double limit) {
    var result = limit;
    for (final c in columns) {
      final to = c.center - from;
      final along = to.x * direction.x + to.y * direction.y;
      final chord = c.radius * c.radius - (to.lengthSquared - along * along);
      if (chord <= 0) continue;
      final hit = along - math.sqrt(chord);
      if (hit >= 0 && hit < result) result = hit;
    }
    for (final b in bodies) {
      final to = b.center - from;
      final along = to.x * direction.x + to.y * direction.y;
      final chord = b.radius * b.radius - (to.lengthSquared - along * along);
      if (along <= 0 || chord <= 0) continue;
      result = math.min(result, along + math.sqrt(chord));
    }
    return result;
  }
}

/// Лучи взгляда по возрастанию угла: угол от [facing], направление и докуда видно.
class _Rays {
  final List<double> offsets;
  final double facing;
  final double limit;
  final Float64List cos;
  final Float64List sin;
  final Float64List lengths;

  _Rays(this.offsets, this.facing, this.limit)
    : cos = Float64List(offsets.length),
      sin = Float64List(offsets.length),
      lengths = Float64List(offsets.length)..fillRange(0, offsets.length, limit) {
    for (var i = 0; i < offsets.length; i++) {
      cos[i] = math.cos(facing + offsets[i]);
      sin[i] = math.sin(facing + offsets[i]);
    }
  }

  _Rays._(this.offsets, this.facing, this.limit, this.cos, this.sin, this.lengths);

  _Rays copy() => _Rays._(offsets, facing, limit, cos, sin, Float64List.fromList(lengths));

  bool get isEmpty => offsets.isEmpty;

  /// Номера лучей, идущих через круг радиуса [radius] в [way] от глаз; глаза внутри круга — все.
  void across(Vec2 way, double radius, void Function(int) visit) {
    if (isEmpty) return;
    final distance = way.length;
    if (distance <= radius) {
      for (var i = 0; i < offsets.length; i++) {
        visit(i);
      }
      return;
    }
    final edge = math.asin(radius / distance) + 1e-9;
    var middle = math.atan2(way.y, way.x) - facing;
    while (middle - edge > offsets.first) {
      middle -= 2 * math.pi;
    }
    for (; middle - edge <= offsets.last; middle += 2 * math.pi) {
      for (var i = _firstFrom(middle - edge); i < offsets.length && offsets[i] <= middle + edge; i++) {
        visit(i);
      }
    }
  }

  /// Номер первого луча с углом не меньше [angle].
  int _firstFrom(double angle) {
    var (low, high) = (0, offsets.length);
    while (low < high) {
      final middle = (low + high) >> 1;
      if (offsets[middle] < angle) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low;
  }

  Iterable<Vec2> ends(Vec2 from) => [for (var i = 0; i < offsets.length; i++) Vec2(from.x + cos[i] * lengths[i], from.y + sin[i] * lengths[i])];
}

/// Показанный взгляд бойцов: снимки идут 20 раз в секунду, поворот между ними — плавный.
class Gazes {
  static const double _tau = 0.04;

  /// Обзор раскрывается и сужается медленнее поворота: рывок края тени сбивает с толку.
  static const double _angleTau = 0.15;

  final Map<String, double> _shown = {};
  final Map<String, double> _angles = {};

  void update(BattleState state, double dt) {
    _shown.removeWhere((id, _) => state.participant(id) == null);
    _angles.removeWhere((id, _) => state.participant(id) == null);
    for (final p in state.participants) {
      final angle = state.viewAngleOf(p);
      final wide = _angles[p.profileId] ?? angle;
      _angles[p.profileId] = wide + (angle - wide) * (1 - math.exp(-dt / _angleTau));
      final last = _shown[p.profileId];
      _shown[p.profileId] = last == null
          ? p.armorAngle
          : last + SightCone.signed(p.armorAngle - last) * (1 - math.exp(-dt / _tau));
    }
  }

  double of(BattleParticipant p) => _shown[p.profileId] ?? p.armorAngle;

  /// Конус обзора, градусы (TASK-281); null — боец ещё не показан.
  double? angleOf(BattleParticipant p) => _angles[p.profileId];
}
