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
