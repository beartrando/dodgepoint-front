import 'dart:math' as math;

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Свободная дуга углов вокруг владельца: от [from] шириной [width], рад.
typedef SwordArc = ({double from, double width});

/// Раскладка мечей ряда (TASK-135) — как на сервере (free-arcs.ts, sword-rows.ts):
/// мечи поровну по кругу от угла ряда; у стены круг ложится на свободные дуги,
/// каждая — туда и обратно, и мечи отскакивают от стены.
class SwordRowsLayout {
  const SwordRowsLayout._();

  static const double _full = 2 * math.pi;
  static const int _samples = 72;
  static const int _refine = 8;

  static double _wrap(double a) => ((a % _full) + _full) % _full;

  /// Касается ли стены отрезок от [a] до [b] толщиной [radius]: стена арены радиуса
  /// [wall] вокруг [center], колонна радиуса [column] в центре (0 — нет) и колонны вразброс [columns] (TASK-150).
  static bool touchesWall(Vec2 center, double wall, double column, Vec2 a, Vec2 b, double radius,
      {List<BattleColumn> columns = const []}) {
    if (math.max((a - center).length, (b - center).length) + radius >= wall) return true;
    if (column > 0 && _toSegment(center, a, b) - radius <= column) return true;
    for (final c in columns) {
      if (_toSegment(c.center, a, b) - radius <= c.radius) return true;
    }
    return false;
  }

  static double _toSegment(Vec2 p, Vec2 a, Vec2 b) {
    final ab = b - a;
    final len2 = ab.lengthSquared;
    if (len2 == 0) return (p - a).length;
    final t = (((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / len2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).length;
  }

  /// Свободные дуги для меча по радиусу от [from] до [to] вокруг [owner]; null — стен рядом нет.
  static List<SwordArc>? freeArcs(Vec2 owner, double from, double to, double radius,
      {required Vec2 center, required double wall, double column = 0, List<BattleColumn> columns = const []}) {
    if (!touchesWall(center, wall, column, owner, owner, to + radius, columns: columns)) return null;

    bool isFree(double angle) {
      final d = Vec2(math.cos(angle), math.sin(angle));
      return !touchesWall(center, wall, column, owner + d * from, owner + d * to, radius, columns: columns);
    }

    const step = _full / _samples;
    final free = List.generate(_samples, (i) => isFree(i * step));
    if (free.every((f) => f)) return null;

    double edge(double inside, double outside) {
      var a = inside;
      var b = outside;
      for (var i = 0; i < _refine; i++) {
        final m = (a + b) / 2;
        if (isFree(m)) {
          a = m;
        } else {
          b = m;
        }
      }
      return a;
    }

    final arcs = <SwordArc>[];
    for (var i = 0; i < _samples; i++) {
      if (!free[i] || free[(i - 1 + _samples) % _samples]) continue;
      var last = i;
      while (free[(last + 1) % _samples]) {
        last++;
      }
      final start = edge(i * step, (i - 1) * step);
      arcs.add((from: start, width: edge(last * step, (last + 1) * step) - start));
    }
    return arcs;
  }

  /// Угол, на котором меч можно нарисовать (TASK-271): в стене — ближайший край свободной дуги;
  /// null — свободного места нет совсем.
  static double? outOfWall(double angle, List<SwordArc>? arcs) {
    if (arcs == null) return angle;

    double? best;
    var least = double.infinity;
    for (final arc in arcs) {
      final into = _wrap(angle - arc.from);
      if (into <= arc.width) return angle;
      for (final edge in [arc.from, arc.from + arc.width]) {
        final off = _wrap(angle - edge);
        final distance = math.min(off, _full - off);
        if (distance < least) (best, least) = (edge, distance);
      }
    }
    return best;
  }

  /// Углы [n] мечей ряда с углом [phase]; [arcs] — свободные дуги у стены.
  static List<double> angles(int n, double phase, List<SwordArc>? arcs) {
    final step = _full / math.max(1, n);
    final plain = [for (var i = 0; i < n; i++) _wrap(phase + i * step)];
    if (arcs == null || arcs.isEmpty) return plain;

    final total = arcs.fold<double>(0, (sum, a) => sum + a.width);
    if (total <= 0) return plain;

    return [
      for (final angle in plain) _onArcs(angle / _full * total, arcs),
    ];
  }

  static double _onArcs(double u, List<SwordArc> arcs) {
    for (var i = 0; i < arcs.length; i++) {
      final arc = arcs[i];
      if (u < arc.width || i == arcs.length - 1) {
        final s = math.min(1.0, u / arc.width);
        return _wrap(arc.from + arc.width * (s < 0.5 ? 2 * s : 2 - 2 * s));
      }
      u -= arc.width;
    }
    return 0;
  }
}

/// Свободные дуги рядов между кадрами (TASK-155): считаются заново, только если владелец
/// сдвинулся больше [moveTolerance] или сменилась стена; в расчёт идут только колонны рядом.
class SwordArcsCache {
  /// Сдвиг владельца, ед, на который дуги не пересчитываются: на глаз не видно.
  static const double moveTolerance = 1.0;

  /// Больше записей — кэш очищается (участники ушли, бои сменились).
  static const int maxEntries = 512;

  final Map<(String, int), _ArcsEntry> _entries = {};

  List<SwordArc>? of(String id, int row, Vec2 owner, double from, double to, double radius,
      {required Vec2 center, required double wall, double column = 0, List<BattleColumn> columns = const []}) {
    final key = (id, row);
    final cached = _entries[key];
    if (cached != null &&
        (cached.owner - owner).lengthSquared < moveTolerance * moveTolerance &&
        cached.from == from &&
        cached.to == to &&
        cached.wall == wall &&
        cached.column == column &&
        cached.columns == columns.length) {
      return cached.arcs;
    }

    final near = [
      for (final c in columns)
        if ((c.center - owner).length - c.radius <= to + radius) c,
    ];
    final arcs = SwordRowsLayout.freeArcs(owner, from, to, radius, center: center, wall: wall, column: column, columns: near);

    if (_entries.length >= maxEntries) _entries.clear();
    _entries[key] = _ArcsEntry(owner, from, to, wall, column, columns.length, arcs);
    return arcs;
  }
}

class _ArcsEntry {
  final Vec2 owner;
  final double from;
  final double to;
  final double wall;
  final double column;
  final int columns;
  final List<SwordArc>? arcs;

  const _ArcsEntry(this.owner, this.from, this.to, this.wall, this.column, this.columns, this.arcs);
}

/// Плавные перестановки мечей (TASK-167). Мечи ряда у стены раскладываются по свободным
/// дугам; дуги меняются (подошёл к стене, отошёл, повернул) — новые углы отличаются от
/// прежних скачком. Скачок, больший, чем меч проходит за кадр вращением, становится сдвигом:
/// меч рисуется там, где был, и за ~[settle] с доезжает до нового места. Обычное вращение
/// и отскок туда-обратно не сглаживаются — не отстают.
class SwordAngleSmoother {
  /// Время затухания сдвига, с.
  static const double settle = 0.15;
  static const int maxEntries = 512;

  final _rows = <String, _SmoothRow>{};

  /// Сглаживается ли ряд [key] сейчас (сдвиг ещё не погас).
  bool has(String key) => _rows.containsKey(key);

  static double _signed(double a) {
    final w = ((a % (2 * math.pi)) + 2 * math.pi) % (2 * math.pi);
    return w > math.pi ? w - 2 * math.pi : w;
  }

  /// До стольких мечей в ряду меч узнаётся по месту, а не по номеру в списке.
  static const int maxMatched = 32;

  /// Насколько быстрее ряда меч может догонять своё место, доля скорости ряда.
  static const double catchUp = 0.2;

  /// Углы для отрисовки ряда [key]: [target] — где мечи должны быть сейчас, [spin] — скорость
  /// ряда, рад/с; [uniform] — мечи поровну по кругу (без стены): погасший сдвиг больше не
  /// отслеживается. [velocities] — скорости мечей от сервера (TASK-241): сдвиг гаснет не быстрее
  /// [catchUp] скорости ряда.
  ///
  /// Меч сломался или ранен — номера в списке сдвигаются. Поэтому при скачке каждый новый угол
  /// достаётся ближайшему прежнему мечу, и меч не летит на место соседа.
  List<double> apply(String key, List<double> target, double spin, DateTime now,
      {bool uniform = false, List<double>? velocities}) {
    final row = _rows[key];
    final speeds = velocities ?? List.filled(target.length, spin);
    if (row == null) {
      if (!uniform) {
        if (_rows.length >= maxEntries) _rows.clear();
        _rows[key] = _SmoothRow(List.of(target), List.filled(target.length, 0.0), speeds, now);
      }
      return target;
    }

    final dt = (now.difference(row.at).inMicroseconds / 1e6).clamp(0.0, 0.25);
    final maxStep = spin.abs() * dt * 2 + 0.02;
    final decay = math.exp(-dt / settle);
    final offsets = List<double>.filled(target.length, 0.0);
    final result = List<double>.filled(target.length, 0.0);
    var moving = false;

    final jumped = target.length != row.target.length ||
        [for (var i = 0; i < target.length; i++) _signed(target[i] - row.target[i])].any((jump) => jump.abs() > maxStep);
    final matched = jumped && math.max(target.length, row.target.length) <= maxMatched ? _match(row, target, dt) : null;

    for (var i = 0; i < target.length; i++) {
      double offset;
      if (matched != null) {
        offset = matched[i];
      } else {
        final prev = i < row.target.length ? row.target[i] : target[i];
        offset = i < row.offsets.length ? row.offsets[i] : 0.0;
        final jump = _signed(target[i] - prev);
        if (jump.abs() > maxStep) offset -= jump;
        offset = _signed(offset);
      }
      final faded = offset * decay;
      final limit = spin.abs() * catchUp * dt;
      offset = velocities == null ? faded : offset + (faded - offset).clamp(-limit, limit);
      // Остаток меньше ~0.3° глазу не виден — сдвиг погас.
      if (offset.abs() < 0.005) offset = 0;
      if (offset != 0) moving = true;
      offsets[i] = offset;
      result[i] = target[i] + offset;
    }

    if (uniform && !moving) {
      _rows.remove(key);
    } else {
      _rows[key] = _SmoothRow(List.of(target), offsets, speeds, now);
    }
    return result;
  }

  /// Сдвиги новых мест [target] от мечей, нарисованных в прошлый раз: пары — от самых близких;
  /// меч без пары — новый, он сразу на месте.
  static List<double> _match(_SmoothRow row, List<double> target, double dt) {
    final drawn = [for (var j = 0; j < row.target.length; j++) row.target[j] + row.offsets[j] + row.speeds[j] * dt];
    final pairs = <(double, int, int)>[
      for (var i = 0; i < target.length; i++)
        for (var j = 0; j < drawn.length; j++) (_signed(drawn[j] - target[i]), i, j),
    ]..sort((a, b) => a.$1.abs().compareTo(b.$1.abs()));
    final offsets = List<double>.filled(target.length, 0.0);
    final placed = <int>{};
    final used = <int>{};

    for (final (offset, i, j) in pairs) {
      if (placed.contains(i) || used.contains(j)) continue;
      placed.add(i);
      used.add(j);
      offsets[i] = offset;
    }
    return offsets;
  }
}

class _SmoothRow {
  _SmoothRow(this.target, this.offsets, this.speeds, this.at);

  final List<double> target;
  final List<double> offsets;
  final List<double> speeds;
  final DateTime at;
}
