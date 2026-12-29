import 'dart:math' as math;

/// Накал боя (TASK-279): от него зависят темп и то, кто играет.
enum Heat { calm, tense, fight, peril }

/// Нота или удар внутри доли.
class ScoreNote {
  final String sound;

  /// Высота по MIDI; у ударных 0.
  final int note;

  /// Когда внутри доли, 0..1, и сколько долей звучит; 0 — до конца записи.
  final double at;
  final double length;
  final double gain;

  /// Слева −1, справа 1.
  final double pan;

  const ScoreNote(this.sound, this.at, this.gain, {this.note = 0, this.length = 0, this.pan = 0});
}

class _Tone {
  final double at;
  final double length;

  /// Ступень лада от тоники.
  final int degree;

  const _Tone(this.at, this.length, this.degree);
}

/// Сочиняет музыку боя долю за долей (TASK-279). Тональность, лад, рифф, ход басов и напев выпадают по [seed],
/// каждые 16 тактов — новая тема. Накал меняет состав и темп прямо со следующей доли, тема при этом та же.
class Score {
  static const int beatsInBar = 4;
  static const int _phrase = 4 * beatsInBar;
  static const int _theme = 4 * _phrase;

  /// Ударов в минуту на каждый накал.
  static const List<double> tempos = [112, 130, 144, 156];

  static const List<List<int>> _scales = [
    [0, 2, 3, 5, 7, 8, 10],
    [0, 1, 3, 5, 7, 8, 10],
    [0, 2, 3, 5, 7, 9, 10],
  ];

  /// Ступени басов, по два такта на каждую.
  static const List<List<int>> _progressions = [
    [0, 0, 5, 6], [0, 5, 2, 6], [0, 6, 5, 6], [0, 3, 5, 0], [0, 2, 6, 0], [0, 5, 3, 6], //
  ];

  /// Рифф на такт восьмыми: ступень от баса, null — пропуск.
  static const List<List<int?>> _riffs = [
    [0, 0, 7, 0, 0, 7, 6, 4], [0, 0, 0, 7, 0, 0, 4, 6], [0, null, 0, 7, null, 0, 4, 6],
    [0, null, null, 0, 0, null, 7, null], [0, 0, 4, 0, 0, 0, 6, 4], [0, 7, 0, 6, 0, 4, 0, 2], //
  ];
  static const List<List<int?>> _turns = [
    [0, 0, 7, 0, 4, 4, 6, 7], [0, 7, 6, 4, 2, 4, 6, 7], [0, null, 0, null, 4, 4, 6, 6], [0, 0, 7, 6, 4, 2, 1, 1], //
  ];
  static const List<List<double>> _rhythms = [
    [2, 1, 1], [1, 1, 2], [2, 2], [3, 1], [1.5, 0.5, 1, 1], [1, 1, 1, 1], //
  ];

  /// Лишние средние барабаны на такт: где и как сильно.
  static const List<List<(double, double)>> _syncopes = [
    [(2.5, .4), (3.5, .5)], [(0.5, .4), (0.75, .5), (2.5, .4), (2.75, .5)], [(1.5, .5), (3.75, .5)], [(1.75, .4), (2.25, .45), (3.5, .55)], //
  ];

  final math.Random _random;
  late final int _tonic = 36 + _random.nextInt(6);
  late final List<int> _scale = _scales[_random.nextInt(_scales.length)];

  late List<int> _progression;
  late List<int?> _riff;
  late List<int?> _turn;
  late List<(double, double)> _syncope;
  late List<List<_Tone>> _melodies;

  int _beat = 0;
  double _bpm;
  Heat _heat;

  Score(int seed, {Heat heat = Heat.calm}) : _random = math.Random(seed), _heat = heat, _bpm = tempos[heat.index];

  /// Темп доли, которую вернул последний [next].
  double get bpm => _bpm;

  /// Следующая доля боя с накалом [heat].
  List<ScoreNote> next(Heat heat) {
    if (_beat % _theme == 0) _compose();

    // Разгоняемся за несколько долей, остываем вдвое медленнее.
    final goal = tempos[heat.index];
    _bpm += (goal - _bpm).clamp(-1.5, 3);

    final at = _beat++;
    final beat = at % beatsInBar;
    final bar = at ~/ beatsInBar % 16;
    final last = bar % 4 == 3;
    final root = _progression[bar ~/ 2 % 4];
    final notes = [
      ..._drums(heat, beat, last),
      ..._bass(heat, beat, last, root),
      ..._voices(heat, at % _theme, beat, last),
      // Бой разгорелся — это слышно сразу, а не с нового такта.
      if (heat.index > _heat.index && heat.index >= Heat.fight.index) ...const [ScoreNote('big', 0, 1), ScoreNote('shout', 0, .9)],
    ];
    _heat = heat;

    return notes;
  }

  Iterable<ScoreNote> _drums(Heat heat, int beat, bool last) sync* {
    final fill = last && beat == 3;
    switch (heat) {
      case Heat.calm:
        // Сердце.
        if (beat.isEven) yield ScoreNote('big', 0, beat == 0 ? .6 : .45);
        if (beat == 0) yield const ScoreNote('big', .5, .3);
      case Heat.tense:
        if (beat.isEven) yield ScoreNote('big', 0, beat == 0 ? .9 : .7);
        if (beat == 1) yield const ScoreNote('big', .5, .45);
        if (beat == 3) yield const ScoreNote('mid', 0, .55, pan: .2);
        if (fill) yield const ScoreNote('mid', .5, .6, pan: -.2);
      case Heat.fight || Heat.peril:
        yield ScoreNote('big', 0, const [1.0, .75, .9, .75][beat]);
        if (beat.isOdd) yield ScoreNote('mid', 0, beat == 1 ? .8 : .9, pan: .15);
        for (final (at, gain) in _syncope) {
          if (at.floor() == beat && !fill) yield ScoreNote('mid', at - beat, gain, pan: -.3);
        }
        if (heat == Heat.peril && beat == 2) yield const ScoreNote('big', .5, .6);
        if (fill) {
          for (var i = 1; i < 4; i++) {
            yield ScoreNote('mid', i / 4, .5 + .15 * i, pan: i.isEven ? .3 : -.3);
          }
        }
    }

    final ticks = const [0, 2, 2, 4][heat.index];
    for (var i = 0; i < ticks; i++) {
      yield ScoreNote('stick', i / ticks, i.isOdd ? 1 : .55, pan: .35);
    }
  }

  Iterable<ScoreNote> _bass(Heat heat, int beat, bool last, int root) sync* {
    if (beat == 0) yield ScoreNote('drone', 0, const [1.0, .8, .55, .5][heat.index], note: _bassNote(root));
    if (heat == Heat.calm) return;

    final line = last ? _turn : _riff;
    final gain = const [0, .55, .9, 1][heat.index].toDouble();
    for (var i = 0; i < 2; i++) {
      final step = line[beat * 2 + i];
      if (step == null) continue;
      final note = _bassNote(root, step);
      yield ScoreNote('chop', i / 2, i == 0 ? gain : gain * .75, note: note, length: .4);
      // На пределе рифф переходит в галоп.
      if (heat == Heat.peril && i == 1) yield ScoreNote('chop', .75, gain * .7, note: note, length: .2);
    }
  }

  Iterable<ScoreNote> _voices(Heat heat, int at, int beat, bool last) sync* {
    final phrase = at ~/ _phrase;
    final singers = switch (heat) {
      Heat.calm || Heat.tense => const <String>[],
      Heat.fight => const [['choir'], ['horn'], ['choir'], <String>[]][phrase],
      Heat.peril => const [['cry'], ['choir', 'horn'], ['cry'], ['cry', 'horn']][phrase],
    };
    for (final tone in _melodies[phrase]) {
      if (tone.at.floor() != at % _phrase) continue;
      for (final singer in singers) {
        yield ScoreNote(singer, tone.at - tone.at.floor(), .9, note: _tonic + 12 + _semitones(tone.degree), length: tone.length);
      }
    }

    // Горло — где напев молчит, и в конце каждой фразы.
    final throat = heat == Heat.calm ? last && beat == 0 : singers.isEmpty ? beat.isEven : last && beat == 2;
    if (throat) yield ScoreNote('growl', 0, heat == Heat.calm ? .6 : .9, note: _tonic, length: 1.8);
    if (last && beat == 3 && heat.index >= Heat.fight.index) yield ScoreNote('shout', 0, heat == Heat.peril ? 1 : .75);
    if (heat == Heat.peril && beat == 0 && phrase.isOdd) yield const ScoreNote('shout', 0, .6);
  }

  void _compose() {
    _progression = _pick(_progressions);
    _riff = _pick(_riffs);
    _turn = _pick(_turns);
    _syncope = _pick(_syncopes);
    // Первая и третья фразы — одна: напев запоминается.
    final a = _melody(0);
    _melodies = [a, _melody(2), a, _melody(2)];
  }

  /// Напев на четыре такта: идёт по ступеням рядом, на сильной доле — в аккорд баса, в конце — в его основу.
  List<_Tone> _melody(int chord) {
    final tones = <_Tone>[];
    var degree = const [0, 2, 4][_random.nextInt(3)];
    for (var bar = 0; bar < 4; bar++) {
      final root = _progression[chord + bar ~/ 2];
      var at = 0.0;
      if (bar == 3) {
        degree = _nearest(degree, [root]);
        tones.add(_Tone(bar * 4.0, 3, degree));
        break;
      }
      for (final length in _pick(_rhythms)) {
        if (at == 0) {
          degree = _nearest(degree, [root, root + 2, root + 4]);
        } else {
          degree = (degree + const [-2, -1, -1, 1, 1, 2][_random.nextInt(6)]).clamp(-1, 8);
        }
        tones.add(_Tone(bar * 4 + at, length, degree));
        at += length;
      }
    }
    return tones;
  }

  /// Ближайшая к [degree] ступень из [chord] в любой октаве, не выходя из голоса.
  static int _nearest(int degree, List<int> chord) => [
    for (final c in chord)
      for (final octave in const [-7, 0, 7])
        if (c + octave >= -1 && c + octave <= 8) c + octave,
  ].reduce((a, b) => (b - degree).abs() < (a - degree).abs() ? b : a);

  /// Бас [root] держится внизу, [step] — ступень лада над ним.
  int _bassNote(int root, [int step = 0]) => _tonic + _semitones(root + step) - (_scale[root] > 6 ? 12 : 0);

  int _semitones(int degree) => _scale[degree % 7] + 12 * (degree / 7).floor();

  T _pick<T>(List<T> from) => from[_random.nextInt(from.length)];
}
