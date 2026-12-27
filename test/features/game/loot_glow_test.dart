import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';

/// Сгруппированный лутбокс (TASK-191) светится, когда одинаковых больше 20 (TASK-236): чем больше, тем ярче.
void main() {
  const counts = [20, 21, 40, 60, 100, 160, 400, 5000];

  test('до 20 не светится (TASK-236); больше — ярче и шире, предела нет', () {
    expect([1, 2, 20].map(LootArt.glow), everyElement(0));
    expect(LootArt.reach(20), LootArt.extent);

    for (var i = 1; i < counts.length; i++) {
      expect(LootArt.glow(counts[i]), greaterThan(LootArt.glow(counts[i - 1])));
      expect(LootArt.reach(counts[i]), greaterThan(LootArt.reach(counts[i - 1])));
    }
    expect(LootArt.glow(1000000), lessThanOrEqualTo(1));
  });

  test('TASK-211, TASK-236: цвет — по числу, границы 40, 60, 100, 160', () {
    final colors = [21, 41, 61, 101, 161].map(LootArt.glowColor).toList();
    expect(colors.toSet(), hasLength(5));
    expect([40, 60, 100, 160, 1000].map(LootArt.glowColor), colors);
    expect(colors.last, const Color(0xFFFFFFFF));
  });

  testWidgets('на экране: светятся только группы больше 20, без ореола редкости', (tester) async {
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
      ], 1, scale: 2, swordsman: true);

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

      // Фон — (27, 42, 27).
      expect(light(0), lessThan(45));
      for (var i = 1; i < counts.length; i++) {
        expect(light(i), greaterThan(light(0) + 40), reason: '${counts[i]} светится');
      }

      final shot = Platform.environment['LOOT_SHOT'];
      if (shot != null) File(shot).writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      art.dispose();
    });
  });
}
