import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/flame/shot_glow.dart';

void main() {
  test(
    'свечение снаряда (TASK-239): до 25 урона нет, границы 50, 75, 125, 200 — цвета как у лутбоксов',
    () {
      expect([5, 25].map(ShotGlow.strength), [0, 0]);

    final colors = [21, 41, 61, 101, 161].map(LootArt.glowColor).toList();

      expect([30, 55, 80, 130, 205].map(ShotGlow.color), colors);
      expect([50, 75, 125, 200, 2500].map(ShotGlow.color), colors);
    },
  );

  test('чем больше урон, тем ярче, но не ярче полного', () {
    final glow = [
      30,
      50,
      75,
      125,
      200,
      500,
      5000,
    ].map(ShotGlow.strength).toList();

    for (var i = 1; i < glow.length; i++) {
      expect(glow[i], greaterThan(glow[i - 1]));
    }
    expect(glow.first, greaterThan(0.3));
    expect(glow.last, lessThan(1));
  });
}
