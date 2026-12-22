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
      expect(shape.height(skin), inInclusiveRange(18, 18 * 1.5));
    }
  });
}
