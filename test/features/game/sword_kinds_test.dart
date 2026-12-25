import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

void main() {
  test('TASK-141: вид мечей лутбокса и бойца — камень, ножницы, бумага; старые скины — камень', () {
    final pickup = BattleConverter.pickupFromProto(battle_proto.BattlePickup()
      ..weaponType = battle_proto.WeaponType.WEAPON_TYPE_SWORDS
      ..swordSkin = battle_proto.SwordSkin.SWORD_SKIN_SCISSORS);

    expect([pickup.isSwords, pickup.swordSkin], [true, SwordSkin.scissors]);
    expect(BattleConverter.pickupFromProto(battle_proto.BattlePickup()).swordSkin, SwordSkin.rock);
  });

  test('TASK-141: камень, ножницы, бумага рисуются в пределах рисунка, одной длины', () {
    const shape = SwordShape(18, 14);

    for (final skin in SwordSkin.values) {
      for (final wounded in [false, true]) {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder, const Rect.fromLTWH(-100, -100, 300, 200));

        shape.paint(canvas, skin, wounded: wounded);
        WeaponVisuals.paintSwordKindGlyph(canvas, Offset.zero, 20, skin, const Color(0xFFFFFFFF));
        recorder.endRecording().dispose();
      }
      expect(shape.height(skin), inInclusiveRange(18, 18 * 2));
    }
  });

  test('TASK-193: руки — короче меча и целиком внутри своей клетки, края не обрезаны', () async {
    const shape = SwordShape(18, 14);
    const scale = 4.0;

    for (final skin in [SwordSkin.rock, SwordSkin.scissors, SwordSkin.paper]) {
      for (final wounded in [false, true]) {
        final width = ((shape.length + shape.width) * scale).ceil();
        final height = (shape.height(skin) * scale).ceil();
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)
          ..translate((shape.width / 2 - shape.start) * scale, height / 2)
          ..scale(scale);
        shape.paint(canvas, skin, wounded: wounded);

        final image = await recorder.endRecording().toImage(width, height);
        final data = (await image.toByteData())!;
        bool inked(int x, int y) => data.getUint8((y * width + x) * 4 + 3) > 0;

        final columns = [for (var x = 0; x < width; x++) if ([for (var y = 0; y < height; y++) y].any((y) => inked(x, y))) x];
        expect([for (var x = 0; x < width; x++) if (inked(x, 0) || inked(x, height - 1)) x], isEmpty, reason: '$skin обрезан');
        expect((columns.last - columns.first) / scale, lessThan(shape.length * 0.75), reason: '$skin');
      }
    }
  });

  test('TASK-201: у камня, ножниц и бумаги разный цвет руки, раненая рука его сохраняет', () async {
    const shape = SwordShape(18, 14);
    const hands = [SwordSkin.rock, SwordSkin.scissors, SwordSkin.paper];

    expect(hands.map(SwordShape.accent).toSet(), hasLength(3));
    for (final skin in hands) {
      for (final wounded in [false, true]) {
        final recorder = PictureRecorder();
        shape.paint(Canvas(recorder)..translate(20, 40), skin, wounded: wounded);
        final data = (await (await recorder.endRecording().toImage(80, 80)).toByteData())!;
        final color = SwordShape.accent(skin).toARGB32();
        final rgba = ((color & 0xFFFFFF) << 8) | 0xFF;
        final painted = [for (var i = 0; i < data.lengthInBytes; i += 4) data.getUint32(i)].where((c) => c == rgba);

        expect(painted.length, greaterThan(60), reason: '$skin, ранен: $wounded');
      }
    }
  });
}
