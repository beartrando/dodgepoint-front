import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/audio/audio_player.dart';

class _FakePlayer implements ap.AudioPlayer {
  final contexts = <ap.AudioContext?>[];

  @override
  Future<void> setReleaseMode(ap.ReleaseMode releaseMode) async {}

  @override
  Future<void> play(
    ap.Source source, {
    double? volume,
    double? balance,
    ap.AudioContext? ctx,
    Duration? position,
    ap.PlayerMode? mode,
  }) async => contexts.add(ctx);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('sound effect does not take the audio focus from the background music', () async {
    final player = _FakePlayer();

    await AudioPlayer(player: player).play('audio/effects/reject-move.wav');

    expect(player.contexts.single?.android.audioFocus, ap.AndroidAudioFocus.none);
  });
}
