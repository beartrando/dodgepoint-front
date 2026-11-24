import 'package:front/features/game/domain/entities.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Target selection rules: enemies are ordered by distance to the player,
/// stepping moves along that order and stops at either end.
class TargetSelector {
  const TargetSelector();

  /// Enemies sorted from nearest to farthest (stable by id on ties).
  List<Enemy> sortedByDistance(Iterable<Enemy> enemies, Vec2 from) {
    final list = enemies.toList();
    list.sort((a, b) {
      final cmp = a.position
          .distanceSquaredTo(from)
          .compareTo(b.position.distanceSquaredTo(from));
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });
    return list;
  }

  Enemy? nearest(Iterable<Enemy> enemies, Vec2 from) {
    final sorted = sortedByDistance(enemies, from);
    return sorted.isEmpty ? null : sorted.first;
  }

  /// [direction] > 0 selects the next farther enemy, < 0 the next nearer one.
  /// When [current] is missing from [enemies], falls back to the nearest.
  Enemy? step({
    required Iterable<Enemy> enemies,
    required Vec2 from,
    required Enemy? current,
    required int direction,
  }) {
    final sorted = sortedByDistance(enemies, from);
    if (sorted.isEmpty) return null;

    final index = current == null ? -1 : sorted.indexOf(current);
    if (index < 0) return sorted.first;

    final next = (index + direction.sign).clamp(0, sorted.length - 1);
    return sorted[next];
  }
}
