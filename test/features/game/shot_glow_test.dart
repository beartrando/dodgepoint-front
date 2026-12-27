import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/shot_glow.dart';

void main() {
  test('свечение снаряда (TASK-239): до 5 урона нет, границы 10, 15, 25, 40 — цвета как у лутбоксов', () {
    expect([1, 5].map(ShotGlow.strength), [0, 0]);

    final colors = [21, 41, 61, 101, 161].map(LootArt.glowColor).toList();

    expect([6, 11, 16, 26, 41].map(ShotGlow.color), colors);
    expect([10, 15, 25, 40, 500].map(ShotGlow.color), colors);
  });

  test('чем больше урон, тем ярче, но не ярче полного', () {
    final glow = [6, 10, 15, 25, 40, 100, 1000].map(ShotGlow.strength).toList();

    for (var i = 1; i < glow.length; i++) {
      expect(glow[i], greaterThan(glow[i - 1]));
    }
    expect(glow.first, greaterThan(0.3));
    expect(glow.last, lessThan(1));
  });
}
