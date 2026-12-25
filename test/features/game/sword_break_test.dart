import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/sword_breaks.dart';
import 'package:front/infrastructure/audio/audio_player.dart';
import 'package:front/infrastructure/audio/sword_break_sound.dart';

class _Player implements AudioPlayer {
  final List<double> log;
  _Player(this.log);

  @override
  Future<void> play(String asset, {bool loop = false, double volume = 1}) async => log.add(volume);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Звук ломающегося меча (TASK-181): только свои.
void main() {
  BattleParticipant me(int swords, {ParticipantState state = ParticipantState.active, double progress = 0, bool shooter = false}) =>
      BattleParticipant(
        profileId: 'me',
        state: state,
        connected: true,
        position: Vec2.zero,
        velocity: Vec2.zero,
        radius: 18,
        lives: 5,
        invulnerableUntil: null,
        targetId: null,
        aim: Vec2.zero,
        primary: shooter ? null : const BattleWeapon(WeaponPattern.single, Rarity.common, WeaponType.swords),
        swords: [BattleSwordRow(count: swords)],
        victoryProgress: progress,
      );

  test('сломанные — разница между снимками; прибавка, апгрейд, выбывание и смена оружия — нет', () {
    final breaks = SwordBreaks();

    expect([me(10), me(10), me(7), me(9), me(8)].map(breaks.observe), [0, 0, 3, 0, 1]);
    // Апгрейд: мечи обменяны на один постоянный.
    expect(breaks.observe(me(1, progress: 0.51)), 0);
    expect(breaks.observe(me(5, progress: 0.52)), 0);
    expect(breaks.observe(me(4, progress: 0.52)), 1);
    expect(breaks.observe(me(0, state: ParticipantState.eliminated)), 0);
    expect(breaks.observe(me(3)), 0);
    expect(breaks.observe(me(0, shooter: true)), 0);
    expect(breaks.observe(null), 0);
  });

  test('массовая ломка: не чаще раза в 90 мс, больше мечей — громче; выключен в настройках — молчит', () {
    final log = <double>[];
    var at = DateTime(2026);
    var enabled = true;
    final sound = SwordBreakSound(players: [_Player(log), _Player(log)], enabled: () => enabled, now: () => at);

    // Секунда по 20 снимков, в каждом ломается по 10.
    for (var i = 0; i < 20; i++) {
      sound.play(10);
      at = at.add(const Duration(milliseconds: 50));
    }
    expect(log.length, 10);
    expect(log.last, 1);

    at = at.add(const Duration(seconds: 1));
    sound.play(1);
    expect(log.last, 0.4);

    enabled = false;
    at = at.add(const Duration(seconds: 1));
    sound.play(50);
    expect(log.length, 11);
  });
}
