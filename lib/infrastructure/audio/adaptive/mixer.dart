import 'dart:math' as math;
import 'dart:typed_data';

import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/adaptive/sound_kit.dart';

class _Voice {
  final Int16List samples;
  final double speed;
  final double left;
  final double right;
  final bool drum;

  /// Сколько отсчётов до начала и сколько звучать.
  int wait;
  int life;
  double position = 0;

  _Voice(this.samples, this.speed, this.left, this.right, this.drum, this.wait, this.life);
}

/// Сводит ноты в готовый звук: стерео, 16 бит.
class Mixer {
  static const Map<String, double> _levels = {
    'big': 0.46, 'mid': 0.32, 'stick': 0.07, 'chop': 0.24, 'drone': 0.15,
    'choir': 0.27, 'cry': 0.27, 'horn': 0.17, 'growl': 0.22, 'shout': 0.28, //
  };

  /// Конец оборванной ноты гаснет за столько секунд.
  static const double _release = 0.12;

  /// Под большой удар остальное приседает: на столько и за столько секунд возвращается.
  static const double _duck = 0.4;
  static const double _duckTau = 0.09;

  static const int _maxVoices = 40;

  final SoundKit kit;
  final List<_Voice> _voices = [];
  double _dip = 0;
  int _takes = 0;

  Mixer(this.kit);

  int get rate => kit.rate;

  /// Нота прозвучит через [delay] отсчётов; [beat] — отсчётов в доле.
  void add(ScoreNote note, int delay, double beat) {
    final sound = kit.pick(note.sound, note.note, _takes++);
    final speed = sound.note == 0 ? 1.0 : math.pow(2, (note.note - sound.note) / 12).toDouble();
    final whole = (sound.samples.length - 1) ~/ speed;
    final life = note.length > 0 ? math.min(whole, (note.length * beat + _release * rate).round()) : whole;
    final gain = _levels[note.sound]! * note.gain / 32768;
    final angle = (note.pan + 1) * math.pi / 4;

    if (_voices.length >= _maxVoices) _voices.removeAt(0);
    _voices.add(_Voice(
      sound.samples, speed, gain * math.cos(angle) * math.sqrt2, gain * math.sin(angle) * math.sqrt2,
      note.sound == 'big' || note.sound == 'mid', delay, life, //
    ));
  }

  Int16List render(int frames) {
    final drums = Float64List(frames * 2);
    final rest = Float64List(frames * 2);
    // Где бьют большие барабаны — там приседает остальное.
    final dips = Float64List(frames);
    final release = _release * rate;

    for (final v in _voices) {
      if (v.wait >= frames) {
        v.wait -= frames;
        continue;
      }
      final start = v.wait;
      v.wait = 0;
      if (v.drum && v.position == 0) dips[start] += v.left + v.right;

      final out = v.drum ? drums : rest;
      final count = math.min(frames - start, v.life);
      var position = v.position;
      for (var i = 0; i < count; i++) {
        final at = position.toInt();
        final a = v.samples[at];
        final left = v.life - i;
        final x = (a + (v.samples[at + 1] - a) * (position - at)) * (left < release ? left / release : 1);
        final o = (start + i) * 2;
        out[o] += x * v.left;
        out[o + 1] += x * v.right;
        position += v.speed;
      }
      v.position = position;
      v.life -= count;
    }
    _voices.removeWhere((v) => v.life <= 0);

    final decay = math.exp(-1 / (_duckTau * rate));
    const full = 0.46 * 2 / 32768;
    final result = Int16List(frames * 2);
    for (var i = 0; i < frames; i++) {
      _dip = math.min(1, _dip * decay + dips[i] / full);
      final open = 1 - _duck * _dip;
      for (var o = i * 2; o < i * 2 + 2; o++) {
        result[o] = (_soft(drums[o] + rest[o] * open) * 29000).round();
      }
    }
    return result;
  }

  /// Мягкий ограничитель: громкое сжимается, а не трещит.
  static double _soft(double x) {
    final y = (x * 1.5).clamp(-3.0, 3.0);
    return y * (27 + y * y) / (27 + 9 * y * y);
  }
}
