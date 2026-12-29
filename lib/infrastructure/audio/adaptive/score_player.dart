import 'dart:math' as math;
import 'dart:typed_data';

import 'package:front/infrastructure/audio/adaptive/mixer.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';

/// Режет доли партитуры на куски звука.
class ScorePlayer {
  final Score score;
  final Mixer mixer;

  /// Сколько отсчётов осталось до следующей доли.
  double _left = 0;

  ScorePlayer(this.score, this.mixer);

  Int16List render(int frames, Heat heat) {
    while (_left < frames) {
      final notes = score.next(heat);
      final beat = mixer.rate * 60 / score.bpm;
      for (final note in notes) {
        mixer.add(note, (_left + note.at * beat).round(), beat);
      }
      _left += beat;
    }
    _left = math.max(0, _left - frames);
    return mixer.render(frames);
  }
}
