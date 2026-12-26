import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';

/// Сгруппированный лутбокс (TASK-191) светится: чем больше в нём одинаковых, тем ярче.
void main() {
  const counts = [1, 2, 3, 5, 10, 30, 100, 1000];

  test('одиночный не светится; больше — ярче и шире, предела нет', () {
    expect(LootArt.glow(1), 0);
    expect(LootArt.reach(1), LootArt.extent);

    for (var i = 1; i < counts.length; i++) {
      expect(LootArt.glow(counts[i]), greaterThan(LootArt.glow(counts[i - 1])));
      expect(LootArt.reach(counts[i]), greaterThan(LootArt.reach(counts[i - 1])));
    }
    expect(LootArt.glow(1000000), lessThanOrEqualTo(1));
  });

  test('TASK-211: цвет — по числу, границы 20, 40, 60, 100', () {
    final colors = [2, 21, 41, 61, 101].map(LootArt.glowColor).toList();
    expect(colors.toSet(), hasLength(5));
    expect([20, 40, 60, 100, 1000].map(LootArt.glowColor), colors);
    expect(colors.last, const Color(0xFFFFFFFF));
  });

  testWidgets('на экране: вокруг большего светлее', (tester) async {
    await tester.runAsync(() async {
      const cell = 240.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawColor(const Color(0xFF1B2A1B), BlendMode.src);
      final art = LootArt();

      canvas.scale(2);
      art.paint(canvas, [
        for (final (row, bonus) in [BonusKind.sword, BonusKind.heart, BonusKind.blast].indexed)
          for (final (i, count) in counts.indexed)
            (
              BattlePickup(id: '$i', position: Vec2.zero, radius: 14, bonus: bonus, count: count),
              Offset((i + 0.5) * cell / 2, (row + 0.5) * cell / 2),
            ),
      ], 1, scale: 2);

      final image = await recorder.endRecording().toImage((cell * counts.length).toInt(), (cell * 3).toInt());
      final data = (await image.toByteData())!;

      // Яркость кольца рядом с лутбоксом «+1» (вне кристалла) — по самому яркому каналу: цвета разные.
      double light(int i) {
        var sum = 0;
        for (final (dx, dy) in const [(-46, 0), (46, 0), (0, -52)]) {
          final at = 4 * ((cell / 2 + dy).toInt() * image.width + ((i + 0.5) * cell + dx).toInt());
          sum += [for (var c = 0; c < 3; c++) data.getUint8(at + c)].reduce(math.max);
        }
        return sum / 3;
      }

      for (var i = 1; i < counts.length; i++) {
        expect(light(i), greaterThan(light(i - 1)), reason: '${counts[i]} ярче ${counts[i - 1]}');
      }

      final shot = Platform.environment['LOOT_SHOT'];
      if (shot != null) File(shot).writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      art.dispose();
    });
  });
}
