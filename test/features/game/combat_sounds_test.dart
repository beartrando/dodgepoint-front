import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/combat_sounds.dart';

final _later = DateTime.now().add(const Duration(minutes: 1));

BattleEffect _effect(BonusKind kind, {int charges = 0, DateTime? until}) =>
    BattleEffect(kind: kind, rarity: Rarity.common, until: until ?? _later, charges: charges);

BattleParticipant _fighter(String id, double x, {double lives = 3, double facing = 0, List<BattleEffect> effects = const []}) => BattleParticipant(
  profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, 500), velocity: Vec2.zero, radius: 18, lives: lives,
  invulnerableUntil: null, targetId: null, aim: Vec2.zero, armorAngle: facing, effects: effects,
);

BattleState _state(List<BattleParticipant> participants, {List<BattlePickup> pickups = const [], List<BattleKill> kills = const [], double viewAngle = 90}) => BattleState(
  id: 'b', status: BattleStatus.started, mapWidth: 2000, mapHeight: 1000, projectiles: const [], pickups: pickups, kills: kills,
  receivedAt: DateTime.now(), participants: participants, viewAngle: viewAngle, sight: 1.5,
);

BattlePickup _loot(String id, double x, [int count = 1]) => BattlePickup(id: id, position: Vec2(x, 500), radius: 14, bonus: BonusKind.heart, count: count);

/// Звуки событий командосов (TASK-311): «я» в 500, смотрю вправо.
void main() {
  Map<CombatSound, double> hear(BattleState before, BattleState after) {
    final sounds = CombatSounds(players: const [], enabled: () => false)..hear(before, before.participant('me'));
    return sounds.hear(after, after.participant('me'));
  }

  final me = _fighter('me', 500);

  test('удар: видимый слышно, дальше — тише, за спиной — нет, свой — в полную силу', () {
    double hit(double x, {List<BattleEffect> effects = const []}) =>
        hear(_state([me, _fighter('a', x, effects: effects)]), _state([me, _fighter('a', x, lives: 2, effects: effects)]))[CombatSound.hit] ?? 0;
    expect(hit(600), greaterThan(hit(900)));
    expect(hit(900), greaterThan(0));
    expect([hit(300), hit(600, effects: [_effect(BonusKind.invisibility)])], [0, 0]);
    expect(hit(300, effects: [_effect(BonusKind.reveal)]), greaterThan(0));
    expect(hear(_state([me]), _state([_fighter('me', 500, lives: 2)])), {CombatSound.hit: 1});
  });

  test('щит снят ударом — звон; истёк сам — тихо', () {
    BattleState shields(int n, [DateTime? until]) => _state([_fighter('me', 500, effects: [if (n > 0) _effect(BonusKind.shield, charges: n, until: until)])]);
    expect(hear(shields(2), shields(1)), {CombatSound.shield: 1});
    expect(hear(shields(1), shields(0)), {CombatSound.shield: 1});
    expect(hear(shields(1, DateTime.now().subtract(const Duration(milliseconds: 1))), shields(0)), isEmpty);
  });

  test('убил я, убили меня — свои звуки вместо удара; чужое убийство — просто удар', () {
    Map<CombatSound, double> kill(String killer, String victim) => hear(
      _state([me, _fighter('a', 600), _fighter('b', 700)]),
      _state([for (final (id, x) in [('me', 500.0), ('a', 600.0), ('b', 700.0)]) _fighter(id, x, lives: id == victim ? 0 : 3)],
          kills: [BattleKill(id: 1, killerId: killer, victimId: victim, weapon: KillWeapon.knife)]),
    );
    expect(kill('me', 'a'), {CombatSound.kill: 1});
    expect(kill('a', 'me'), {CombatSound.death: 1});
    expect(kill('b', 'a').keys, [CombatSound.hit]);
  });

  test('одно убийство звучит один раз, хотя строка держится пять секунд', () {
    final state = _state([me], kills: const [BattleKill(id: 4, killerId: 'me', victimId: 'a', weapon: KillWeapon.knife)]);
    final sounds = CombatSounds(players: const [], enabled: () => false)..hear(_state([me]), me);
    expect(sounds.hear(state, me), {CombatSound.kill: 1});
    expect(sounds.hear(state, me), isEmpty);
    sounds.reset();
    expect(sounds.hear(state, me), isEmpty);
  });

  test('ловушки и лутбокс', () {
    Map<CombatSound, double> starts(BonusKind kind) => hear(_state([me]), _state([_fighter('me', 500, effects: [_effect(kind)])]));
    expect([starts(BonusKind.trap), starts(BonusKind.reveal)], [{CombatSound.trap: 1}, {CombatSound.flash: 1}]);

    expect(hear(_state([me], pickups: [_loot('1', 520)]), _state([me])), {CombatSound.pickup: 1});
    expect(hear(_state([me], pickups: [_loot('1', 800)]), _state([me])), isEmpty);
    // Объединился с соседним, а не подобран.
    expect(hear(_state([me], pickups: [_loot('1', 520), _loot('2', 540)]), _state([me], pickups: [_loot('2', 540, 2)])), isEmpty);
  });

  test('в других играх этих звуков нет', () {
    expect(hear(_state([me], viewAngle: 0), _state([_fighter('me', 500, lives: 1)], viewAngle: 0)), isEmpty);
  });

  test('файлы на месте, не перегружены и не молчат', () {
    for (final sound in CombatSound.values) {
      final bytes = File('assets/${sound.asset}').readAsBytesSync();
      final samples = bytes.buffer.asInt16List(44).map((s) => s.abs());
      expect(samples.reduce(math.max), inInclusiveRange(15000, 32000), reason: sound.name);
      expect(samples.length / 22050, inInclusiveRange(0.1, 0.8), reason: sound.name);
    }
  });
}
