import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/infrastructure/known_pickups.dart';

/// Бонусы по снимкам с одними изменениями (TASK-89).
void main() {
  battle_proto.BattleObject snapshot(Map<String, double> pickups, {List<String>? removed, String id = 'b'}) {
    final battle = battle_proto.BattleObject()
      ..id = id
      ..pickupChanges = removed != null
      ..removedPickupIds.addAll(removed ?? const []);
    pickups.forEach((id, x) {
      battle.pickups.add(
        battle_proto.BattlePickup()
          ..id = id
          ..position = (battle_proto.Vec2()..x = x),
      );
    });
    return battle;
  }

  test('полный список — основа, дальше новые, сдвинувшиеся и исчезнувшие; другой бой — с нуля', () {
    final known = KnownPickups();
    Map<String, double> apply(battle_proto.BattleObject battle) => {
      for (final p in known.apply(battle)) p.id: p.position.x,
    };

    expect(apply(snapshot({'1': 1, '2': 2})), {'1': 1, '2': 2});
    expect(apply(snapshot({}, removed: [])), {'1': 1, '2': 2});
    expect(apply(snapshot({'2': 7, '3': 3}, removed: ['1'])), {'2': 7, '3': 3});
    // Старый сервер и первый снимок после переподключения — полный список.
    expect(apply(snapshot({'9': 9})), {'9': 9});
    expect(apply(snapshot({'5': 5}, removed: [], id: 'other')), {'5': 5});
  });

  test('TASK-220: участок убирает то, чего в нём нет, и добавляет недостающее; остальных не трогает', () {
    final known = KnownPickups()..apply(snapshot({'1': 1, '2': 20, '3': 100, '4': 40}));
    battle_proto.BattlePickupsSection section(String id) => battle_proto.BattlePickupsSection()
      ..battleId = id
      ..left = 10
      ..right = 100
      ..top = -10
      ..bottom = 10
      ..loot = (battle_proto.BattlePickups()
        ..still.add(battle_proto.BattlePickupGroup()
          ..ids.addAll([4, 6])
          ..positions.addAll([40, 0, 60, 0])));

    known.section(section('other'));
    expect(known.apply(snapshot({}, removed: [])).map((p) => p.id), ['1', '2', '3', '4']);

    known.section(section('b'));
    expect({for (final p in known.apply(snapshot({}, removed: []))) p.id: p.position.x}, {'1': 1, '3': 100, '4': 40, '6': 60});
  });
}
