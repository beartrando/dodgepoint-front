import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/flame/sword_art.dart';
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

        shape.paint(canvas, skin, power: HandPower.equal, wounded: wounded);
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
        shape.paint(canvas, skin, power: HandPower.equal, wounded: wounded);

        final image = await recorder.endRecording().toImage(width, height);
        final data = (await image.toByteData())!;
        bool inked(int x, int y) => data.getUint8((y * width + x) * 4 + 3) > 0;

        final columns = [for (var x = 0; x < width; x++) if ([for (var y = 0; y < height; y++) y].any((y) => inked(x, y))) x];
        expect([for (var x = 0; x < width; x++) if (inked(x, 0) || inked(x, height - 1)) x], isEmpty, reason: '$skin обрезан');
        expect((columns.last - columns.first) / scale, lessThan(shape.length * 0.75), reason: '$skin');
      }
    }
  });

  BattleParticipant fighter(SwordSkin skin) => BattleParticipant(
    profileId: 'me', state: ParticipantState.active, connected: true, position: Vec2.zero, velocity: Vec2.zero,
    radius: 18, lives: 3, invulnerableUntil: null, targetId: null, aim: Vec2.zero, skin: skin,
  );

  test('TASK-216: сила рук — против того, чьими глазами смотрим', () {
    List<HandPower> seenBy(SwordSkin? mine) =>
        [for (final skin in [SwordSkin.rock, SwordSkin.scissors, SwordSkin.paper]) HandPower.of(skin, mine == null ? null : fighter(mine))];
    const HandPower weaker = HandPower.weaker, equal = HandPower.equal, stronger = HandPower.stronger;

    expect(seenBy(SwordSkin.rock), [equal, weaker, stronger]);
    expect(seenBy(SwordSkin.scissors), [stronger, equal, weaker]);
    expect(seenBy(SwordSkin.paper), [weaker, stronger, equal]);
    expect(seenBy(SwordSkin.blade), [HandPower.minor, HandPower.minor, HandPower.minor]);
    expect(HandPower.of(SwordSkin.blade, fighter(SwordSkin.blade)), equal);
    expect(seenBy(null), [equal, equal, equal]);
  });

  test('TASK-222: своя рука синяя, слабая зелёная, сильная фиолетовая, для мечей все серые — любого вида, и раненая; меч цвет не меняет', () async {
    const shape = SwordShape(18, 14);
    Future<List<int>> pixels(SwordSkin skin, HandPower power, bool wounded) async {
      final recorder = PictureRecorder();
      shape.paint(Canvas(recorder)..translate(20, 40), skin, power: power, wounded: wounded);
      final data = (await (await recorder.endRecording().toImage(80, 80)).toByteData())!;

      return [for (var i = 0; i < data.lengthInBytes; i += 4) data.getUint32(i)];
    }

    const colors = {HandPower.equal: 0x42A5F5FF, HandPower.weaker: 0x66D96AFF, HandPower.stronger: 0xB967FFFF, HandPower.minor: 0x9AA3ADFF};

    for (final wounded in [false, true]) {
      for (final MapEntry(key: power, value: color) in colors.entries) {
        for (final skin in [SwordSkin.rock, SwordSkin.scissors, SwordSkin.paper]) {
          final painted = (await pixels(skin, power, wounded)).where((c) => c == color);

          expect(painted.length, greaterThan(60), reason: '$skin, $power, ранен: $wounded');
        }
        expect(await pixels(SwordSkin.blade, power, wounded), await pixels(SwordSkin.blade, HandPower.equal, wounded));
      }
    }
  });

  test('TASK-216: в бою у каждой руки свой цвет — и вид, и цвет берутся из своей клетки', () async {
    final art = SwordArt();
    const scale = 2.0;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    const cell = 60.0;

    for (final skin in SwordSkin.values) {
      for (final power in HandPower.values) {
        art.add(Offset(cell * (power.index + 0.5), cell * (skin.index + 0.5)), 0, 18, skin: skin, power: power, extra: 14, wounded: false, scale: scale);
      }
    }
    art.flush(canvas);

    final image = await recorder.endRecording().toImage((cell * HandPower.values.length * scale).toInt(), (cell * 4 * scale).toInt());
    final data = (await image.toByteData())!;
    int count(SwordSkin skin, HandPower power, Color color) {
      final rgba = ((color.toARGB32() & 0xFFFFFF) << 8) | 0xFF;
      final side = (cell * scale).toInt();
      var found = 0;
      for (var y = skin.index * side; y < (skin.index + 1) * side; y++) {
        for (var x = power.index * side; x < (power.index + 1) * side; x++) {
          if (data.getUint32((y * image.width + x) * 4) == rgba) found++;
        }
      }
      return found;
    }

    for (final skin in [SwordSkin.rock, SwordSkin.scissors, SwordSkin.paper]) {
      for (final power in HandPower.values) {
        for (final other in HandPower.values) {
          expect(count(skin, power, SwordShape.accent(skin, other)), other == power ? greaterThan(100) : 0, reason: '$skin $power');
        }
      }
    }
    for (final power in HandPower.values) {
      expect(count(SwordSkin.blade, power, const Color(0xFFE3F2FD)), greaterThan(100));
    }

    final shot = Platform.environment['HANDS_SHOT'];
    if (shot != null) File(shot).writeAsBytesSync((await image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List());
    art.dispose();
  });
}
