import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_list_item.dart';
import 'package:front/features/game/ui/spectator_screen.dart';

BattleListItem _item(String id) => BattleListItem(id: id, arena: ArenaKind.open, players: 1, bots: 1, size: 2, createdAt: null);

/// Что открывает зритель после боя (TASK-200, TASK-206).
void main() {
  test('бой закончился — следующий, сам он пропускается', () {
    expect(SpectatorScreen.nextId([_item('a'), _item('b')], 'a', ended: true), 'b');
    expect(SpectatorScreen.nextId([_item('a')], 'a', ended: true), isNull);
  });

  test('бой не открылся вовремя, но идёт — пробуем его снова', () {
    expect(SpectatorScreen.nextId([_item('a')], 'a', ended: false), 'a');
    expect(SpectatorScreen.nextId([_item('new'), _item('a')], 'a', ended: false), 'new');
    expect(SpectatorScreen.nextId(const [], 'a', ended: false), isNull);
  });
}
