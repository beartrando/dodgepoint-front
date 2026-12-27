import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/infrastructure/ghost_pickups.dart';

/// TASK-220: наехал на лутбокс, а он не подобран, — клиент просит лутбоксы у сервера.
void main() {
  final start = DateTime(2026);
  DateTime at(int ms) => start.add(Duration(milliseconds: ms));

  BattleParticipant me(double x, {double progress = 0}) => BattleConverter.fromProto(
    battle_proto.BattleObject()
      ..participants.add(
        battle_proto.BattleParticipant()
          ..profileId = 'me'
          ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
          ..radius = 20
          ..victoryProgress = progress
          ..position = (battle_proto.Vec2()..x = x),
      ),
  ).participant('me')!;

  BattlePickup box({Vec2 velocity = Vec2.zero, bool handsOnly = false}) =>
      BattlePickup(id: '1', position: Vec2.zero, radius: 14, bonus: BonusKind.sword, velocity: velocity, handsOnly: handsOnly);

  test('проехал насквозь, через секунду ещё лежит — просьба одна на обновление', () {
    final ghosts = GhostPickups();
    final ghost = [box()];

    expect(ghosts.observe(me(100), ghost, at(0)), isFalse);
    expect(ghosts.observe(me(10), ghost, at(100)), isFalse);
    expect(ghosts.observe(me(300), ghost, at(900)), isFalse);
    expect(ghosts.observe(me(300), ghost, at(1100)), isTrue);
    expect(ghosts.observe(me(0), ghost, at(1200)), isFalse);
    expect(ghosts.observe(me(0), ghost, at(20000)), isFalse);

    ghosts.refreshed();
    expect(ghosts.observe(me(0), ghost, at(21000)), isFalse);
    expect(ghosts.observe(me(0), ghost, at(22000)), isTrue);
    // Обновление потерялось — через 40 секунд можно снова.
    expect(ghosts.observe(me(0), ghost, at(62000)), isFalse);
    expect(ghosts.observe(me(0), ghost, at(63000)), isTrue);
  });

  test('вернулись после обрыва — просьба сразу, без игрока тоже; дальше — как обычно', () {
    final ghosts = GhostPickups();

    expect(ghosts.observe(null, const [], at(0), missed: true), isTrue);
    expect(ghosts.observe(me(0), [box()], at(5000)), isFalse);
  });

  test('подобран, изменился на сервере, летит, не для «мечей», рядом или игрока нет — не призрак', () {
    bool asks(List<BattlePickup> first, List<BattlePickup> then, {BattleParticipant? who, bool gone = false}) {
      final ghosts = GhostPickups();
      final player = gone ? null : who ?? me(0);

      ghosts.observe(player, first, at(0));
      return ghosts.observe(player, then, at(1500));
    }

    final [still, flying, hands] = [box(), box(velocity: const Vec2(5, 0)), box(handsOnly: true)];

    expect(asks([still], [still]), isTrue);
    expect(asks([still], []), isFalse);
    expect(asks([still], [box()]), isFalse);
    expect(asks([flying], [flying]), isFalse);
    expect(asks([hands], [hands], who: me(0, progress: 0.7)), isFalse);
    expect(asks([still], [still], who: me(33)), isFalse);
    expect(asks([still], [still], gone: true), isFalse);
  });
}
