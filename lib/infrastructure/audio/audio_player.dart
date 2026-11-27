import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:logger/logger.dart';

final _logger = Logger();

class AudioPlayer {
  final ap.AudioPlayer _player;

  AudioPlayer({ap.AudioPlayer? player}) : _player = player ?? ap.AudioPlayer();

  Future<void> play(String asset, {bool loop = false}) async {
    try {
      await _player.setReleaseMode(
        loop ? ap.ReleaseMode.loop : ap.ReleaseMode.stop,
      );
      await _player.play(ap.AssetSource(asset));
    } catch (error) {
      // В браузере play() отменяется (AbortError), если до старта вызван
      // pause/stop или следующий play — звук просто не доигрывает.
      _logger.d('Sound playback interrupted: $asset', error: error);
    }
  }

  Future<void> stop() => _player.stop();

  Future<void> pause() => _player.pause();

  Future<void> resume() => _player.resume();

  Future<void> dispose() => _player.dispose();
}
