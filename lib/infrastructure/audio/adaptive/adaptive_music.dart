import 'dart:async';

import 'package:front/infrastructure/audio/adaptive/mixer.dart';
import 'package:front/infrastructure/audio/adaptive/pcm_output.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/adaptive/score_player.dart';
import 'package:front/infrastructure/audio/adaptive/sound_kit.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

/// Адаптивная музыка боя (TASK-279): сочиняется на ходу ([Score]) под [heat].
/// Звук готовится чуть вперёд, маленькими кусками: кадры игры не проседают, а накал слышно меньше чем через секунду.
class AdaptiveMusic {
  /// Сколько звука держать готовым, с.
  static const double lead = 0.4;
  static const int _chunksInSecond = 20;
  static const Duration _tick = Duration(milliseconds: 60);

  final Future<SoundKit> Function() _load;
  final PcmOutput _output;

  Heat heat = Heat.calm;

  SoundKit? _kit;
  Timer? _timer;
  bool _busy = false;
  bool _paused = false;

  /// Кто сейчас играет: пока набор читался, бой мог смениться.
  int _session = 0;

  /// Команды выводу — строго по очереди.
  Future<void> _queue = Future.value();

  AdaptiveMusic({required Future<SoundKit> Function() load, PcmOutput output = const PcmOutput()}) : _load = load, _output = output;

  /// false — устройство так не умеет.
  Future<bool> start(int seed) {
    final session = ++_session;
    var ok = true;

    return _run(() async {
      await _close();
      if (session != _session) return;
      try {
        final kit = _kit ??= await _load();
        if (session != _session) return;
        await _output.open(kit.rate);
        if (_paused) await _output.setPaused(true);
        heat = Heat.calm;
        final player = ScorePlayer(Score(seed), Mixer(kit));
        _timer = Timer.periodic(_tick, (_) => unawaited(_feed(player, session)));
      } catch (error) {
        _logger.w('Adaptive music is not available', error: error);
        ok = false;
      }
    }).then((_) => ok);
  }

  Future<void> stop() {
    _session++;
    return _run(_close);
  }

  Future<void> setPaused(bool paused) {
    _paused = paused;
    return _run(() async {
      if (_timer != null) await _output.setPaused(paused);
    });
  }

  Future<void> _close() async {
    final timer = _timer;
    _timer = null;
    if (timer == null) return;
    timer.cancel();
    await _output.close();
  }

  Future<void> _run(Future<void> Function() command) => _queue = _queue.then((_) async {
    try {
      await command();
    } catch (error) {
      _logger.d('Adaptive music output', error: error);
    }
  });

  Future<void> _feed(ScorePlayer player, int session) async {
    if (_busy || _paused) return;
    _busy = true;
    try {
      final rate = player.mixer.rate;
      var queued = await _output.queued();
      while (queued < lead * rate && session == _session) {
        final chunk = player.render(rate ~/ _chunksInSecond, heat);
        await _output.write(chunk);
        queued += chunk.length ~/ 2;
      }
    } catch (error) {
      _logger.w('Adaptive music stopped', error: error);
      if (session == _session) unawaited(stop());
    } finally {
      _busy = false;
    }
  }
}
