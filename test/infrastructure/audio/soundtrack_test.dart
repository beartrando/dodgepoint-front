import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/infrastructure/audio/adaptive/adaptive_music.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/battle_music.dart';
import 'package:front/infrastructure/audio/soundtrack.dart';

class _Songs implements BattleMusic {
  final List<String> log;

  _Songs(this.log);

  @override
  Future<void> play(Object owner, String battleId, List<String> tracks) async => log.add('song $battleId');

  @override
  Future<void> stop(Object owner) async => log.add('song stop');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Adaptive implements AdaptiveMusic {
  final List<String> log;
  bool works = true;

  @override
  Heat heat = Heat.calm;

  _Adaptive(this.log);

  @override
  Future<bool> start(int seed) async {
    log.add('adaptive');
    return works;
  }

  @override
  Future<void> stop() async => log.add('adaptive stop');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Выбор музыки в настройках (TASK-279).
void main() {
  late List<String> log;
  late _Adaptive adaptive;
  late Soundtrack music;
  var mode = MusicMode.static;
  final screen = Object(), next = Object();

  setUp(() {
    log = [];
    adaptive = _Adaptive(log);
    music = Soundtrack(mode: () => mode, songs: _Songs(log), adaptive: adaptive);
  });

  test('статичная — песня', () async {
    mode = MusicMode.static;
    await music.play(screen, 'a', const []);
    expect(log, ['song a']);
  });

  test('адаптивная — одна на бой; не вышло — песня', () async {
    mode = MusicMode.adaptive;
    await music.play(screen, 'a', const []);
    await music.play(screen, 'a', const []);
    expect(log, ['adaptive']);

    adaptive.works = false;
    await music.play(screen, 'b', const []);
    expect(log, ['adaptive', 'adaptive', 'song b']);
  });

  test('закрытый экран не глушит и не меняет музыку следующего', () async {
    mode = MusicMode.adaptive;
    await music.play(screen, 'a', const []);
    await music.play(next, 'b', const []);
    log.clear();
    await music.stop(screen);
    music.setHeat(screen, Heat.peril);
    expect(log, isEmpty);
    expect(adaptive.heat, Heat.calm);

    music.setHeat(next, Heat.fight);
    expect(adaptive.heat, Heat.fight);
    await music.stop(next);
    expect(log, ['song stop', 'adaptive stop']);
  });

  test('настройку сменили посреди боя (TASK-288) — прежняя замолкает, играет выбранная', () async {
    await music.modeChanged();
    expect(log, isEmpty);

    mode = MusicMode.static;
    await music.play(screen, 'a', const []);
    mode = MusicMode.adaptive;
    await music.modeChanged();
    expect(log, ['song a', 'song stop', 'adaptive stop', 'adaptive']);
    log.clear();
    mode = MusicMode.silence;
    await music.modeChanged();
    // Песни сами знают, что выбрана тишина.
    expect(log, ['song stop', 'adaptive stop', 'song a']);

    await music.stop(screen);
    log.clear();
    await music.modeChanged();
    expect(log, isEmpty);
  });
}
