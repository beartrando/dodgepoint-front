import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/audio/adaptive/adaptive_music.dart';
import 'package:front/infrastructure/audio/adaptive/mixer.dart';
import 'package:front/infrastructure/audio/adaptive/pcm_output.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/adaptive/score_player.dart';
import 'package:front/infrastructure/audio/adaptive/sound_kit.dart';

class _FakeOutput implements PcmOutput {
  final log = <String>[];
  int frames = 0;
  bool broken = false;

  @override
  Future<void> open(int rate) async {
    if (broken) throw StateError('no audio');
    log.add('open');
  }

  @override
  Future<void> write(Int16List samples) async => frames += samples.length ~/ 2;

  @override
  Future<int> queued() async => frames;

  @override
  Future<void> setPaused(bool paused) async => log.add(paused ? 'pause' : 'resume');

  @override
  Future<void> close() async => log.add('close');
}

/// Адаптивная музыка (TASK-279).
void main() {
  final kit = SoundKit.parse(ByteData.sublistView(File(SoundKit.asset).readAsBytesSync()));

  String text(List<ScoreNote> notes) => [for (final n in notes) '${n.sound}${n.note}@${n.at}'].join(' ');
  Set<String> sounds(Score score, Heat heat, int beats) => {
    for (var i = 0; i < beats; i++)
      for (final n in score.next(heat)) n.sound,
  };
  double loudness(Int16List x) => math.sqrt(x.fold(0.0, (sum, v) => sum + v * v) / x.length) / 32768;

  test('один бой — одна музыка, у другого — другая', () {
    List<String> play(int seed) {
      final score = Score(seed);
      return [for (var i = 0; i < 64; i++) text(score.next(Heat.fight))];
    }

    expect(play(1), play(1));
    expect(play(1), isNot(play(2)));
  });

  test('чем жарче, тем быстрее и плотнее; затишье — без риффа и хора', () {
    var last = 0;
    for (final heat in Heat.values) {
      final score = Score(3, heat: heat);
      final notes = [for (var i = 0; i < 64; i++) score.next(heat).length].reduce((a, b) => a + b);
      expect(score.bpm, Score.tempos[heat.index]);
      expect(notes, greaterThan(last));
      last = notes;
    }
    expect(sounds(Score(3), Heat.calm, 64), isNot(contains(anyOf('chop', 'choir', 'cry'))));
    expect(sounds(Score(3), Heat.tense, 64), allOf(contains('chop'), isNot(contains('choir'))));
    expect(sounds(Score(3), Heat.fight, 64), containsAll(['chop', 'choir', 'horn']));
    expect(sounds(Score(3), Heat.peril, 64), containsAll(['chop', 'cry', 'shout']));
  });

  test('начало схватки слышно со следующей же доли, темп догоняет за несколько', () {
    final score = Score(5);
    for (var i = 0; i < 5; i++) {
      score.next(Heat.calm);
    }
    expect(score.next(Heat.fight).map((n) => n.sound), containsAll(['big', 'shout']));
    expect(score.bpm, lessThan(120));
    for (var i = 0; i < 12; i++) {
      score.next(Heat.fight);
    }
    expect(score.bpm, Score.tempos[Heat.fight.index]);
  });

  test('ноты — в пределах набора: растягивать запись больше чем на 5 полутонов не приходится', () {
    for (var seed = 0; seed < 60; seed++) {
      final score = Score(seed);
      for (var i = 0; i < 128; i++) {
        for (final n in score.next(Heat.values[i % 4])) {
          expect(n.at, inInclusiveRange(0, 0.999));
          final sound = kit.pick(n.sound, n.note, i);
          if (sound.note > 0) expect((sound.note - n.note).abs(), lessThanOrEqualTo(5), reason: '${n.sound} ${n.note}');
        }
      }
    }
  });

  test('звук ровный: не молчит, не упирается в предел, затишье тише схватки', () {
    double play(Heat heat) {
      final player = ScorePlayer(Score(1, heat: heat), Mixer(kit));
      final parts = [for (var i = 0; i < 400; i++) player.render(kit.rate ~/ 20, heat)];
      final all = Int16List.fromList([for (final p in parts) ...p]);
      expect(all.fold(0, (m, v) => math.max(m, v.abs())), inInclusiveRange(8000, 29000));
      return loudness(all);
    }

    expect(play(Heat.calm), lessThan(play(Heat.fight) * 0.8));
  });

  test('куски сходятся в один звук, как их ни режь', () {
    Int16List play(int frames) {
      final player = ScorePlayer(Score(1, heat: Heat.fight), Mixer(kit));
      return Int16List.fromList([for (var i = 0; i < 44000 ~/ frames; i++) ...player.render(frames, Heat.fight)]);
    }

    final whole = play(4400), parts = play(1100);
    for (var i = 0; i < whole.length; i++) {
      expect((whole[i] - parts[i]).abs(), lessThan(3));
    }
  });

  test('звук готовится чуть вперёд и не больше; пауза и остановка доходят до вывода', () async {
    final output = _FakeOutput();
    final music = AdaptiveMusic(load: () async => kit, output: output);

    expect(await music.start(1), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(output.frames, inInclusiveRange(kit.rate * 0.4, kit.rate * 0.5));

    await music.setPaused(true);
    output.frames = 0;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(output.frames, 0);

    await music.setPaused(false);
    await music.stop();
    expect(output.log, ['open', 'pause', 'resume', 'close']);
    output.frames = 0;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(output.frames, 0);
  });

  test('бой сменился, пока набор читался, — играет только новый', () async {
    final output = _FakeOutput();
    final music = AdaptiveMusic(load: () async => kit, output: output);
    await Future.wait([music.start(1), music.start(2)]);
    expect(output.log, ['open']);
    await music.stop();
  });

  test('вывода нет — false', () async {
    expect(await AdaptiveMusic(load: () async => kit, output: _FakeOutput()..broken = true).start(1), isFalse);
  });
}
