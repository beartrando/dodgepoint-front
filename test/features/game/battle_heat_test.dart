import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_heat.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';

BattleParticipant _fighter(String id, double x, {double lives = 100, int strikes = 0, int team = 0, double speed = 0}) => BattleParticipant(
  profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, 500), velocity: Vec2(speed, 0), radius: 18,
  lives: lives, invulnerableUntil: null, targetId: null, aim: Vec2.zero, strikes: strikes, team: team,
);

BattleState _state(List<BattleParticipant> participants, {double viewAngle = 120, int remainingMs = 0, List<BattleProjectile> shells = const []}) => BattleState(
  id: 'b', status: BattleStatus.started, mapWidth: 2000, mapHeight: 2000, projectiles: shells, pickups: const [],
  receivedAt: DateTime(2026), participants: participants, viewAngle: viewAngle, remainingMs: remainingMs,
);

/// Накал боя для адаптивной музыки (TASK-279): «я» в (1000, 500), смотрю вправо.
void main() {
  final start = DateTime(2026);
  DateTime at(num seconds) => start.add(Duration(milliseconds: (seconds * 1000).round()));
  Heat once(BattleState state) => BattleHeat().observe(state, state.participant('me'), start);

  test('далеко — тихо, на виду — тревога, рядом — схватка', () {
    expect(once(_state([_fighter('me', 1000)])), Heat.calm);
    expect(once(_state([_fighter('me', 1000), _fighter('e', 1800)])), Heat.calm);
    expect(once(_state([_fighter('me', 1000), _fighter('e', 1500)])), Heat.tense);
    expect(once(_state([_fighter('me', 1000), _fighter('e', 1100)])), Heat.fight);
    expect(once(_state([_fighter('me', 1000, team: 1), _fighter('e', 1100, team: 1)])), Heat.calm);
  });

  test('сближаемся — музыка разгорается заранее, расходимся — нет (TASK-285)', () {
    Heat meet(double distance, double mine, double his, {double viewAngle = 0}) =>
        once(_state([_fighter('me', 1000, speed: mine), _fighter('e', 1000 + distance, speed: his)], viewAngle: viewAngle));
    expect([meet(850, 0, 0), meet(850, 195, 0), meet(850, 195, -195)], [Heat.calm, Heat.tense, Heat.fight]);
    expect([meet(550, 0, 0), meet(550, 195, 0), meet(550, -195, 195)], [Heat.tense, Heat.fight, Heat.tense]);
    // В ближнем бою того, кого ещё не видно, музыка не выдаёт.
    expect(meet(850, 195, -195, viewAngle: 90), Heat.calm);
  });

  test('врага за спиной музыка не выдаёт; без конуса обзора он на виду', () {
    final behind = [_fighter('me', 1000), _fighter('e', 900)];
    expect(once(_state(behind)), Heat.calm);
    expect(once(_state(behind, viewAngle: 0)), Heat.fight);
  });

  test('ударили — схватка, мало жизней — предел, выбыл — сразу тихо', () {
    final heat = BattleHeat();
    Heat see(double lives, double second) {
      final state = _state([_fighter('me', 1000, lives: lives)]);
      return heat.observe(state, state.participant('me'), at(second));
    }

    expect(see(100, 0), Heat.calm);
    expect(see(80, 1), Heat.fight);
    expect(see(30, 2), Heat.peril);
    expect(see(0, 3), Heat.calm);
    // Вернулся с полными жизнями — это не удар.
    expect(see(100, 6), Heat.calm);
  });

  test('стихает по ступеньке, а не рывком', () {
    final heat = BattleHeat();
    final near = _state([_fighter('me', 1000), _fighter('e', 1100)]);
    final alone = _state([_fighter('me', 1000)]);
    heat.observe(near, near.participant('me'), at(0));
    Heat see(double second) => heat.observe(alone, alone.participant('me'), at(second));
    expect([see(1), see(3.9), see(4.1), see(6), see(8.2)], [Heat.fight, Heat.fight, Heat.tense, Heat.tense, Heat.calm]);
  });

  test('летящий в меня снаряд — схватка, свой и мимо — нет; конец боя горячее', () {
    BattleProjectile shell(String owner, double way) =>
        BattleProjectile(id: 's', ownerId: owner, position: const Vec2(1150, 500), velocity: Vec2(way, 0), radius: 5);
    final fighters = [_fighter('me', 1000), _fighter('e', 1900)];
    expect(once(_state(fighters, viewAngle: 0, shells: [shell('e', -300)])), Heat.fight);
    expect(once(_state(fighters, viewAngle: 0, shells: [shell('e', 300)])), Heat.calm);
    expect(once(_state(fighters, viewAngle: 0, shells: [shell('me', -300)])), Heat.calm);
    expect(once(_state(fighters, remainingMs: 20000)), Heat.fight);
  });

  test('зрителю смотреть не за кем — тихо', () => expect(BattleHeat().observe(_state([]), null, start), Heat.calm));
}
