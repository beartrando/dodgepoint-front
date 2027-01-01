import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/audio/adaptive/adaptive_music.dart';
import 'package:front/infrastructure/audio/adaptive/sound_kit.dart';
import 'package:front/infrastructure/audio/audio_player.dart';
import 'package:front/infrastructure/audio/battle_music.dart';
import 'package:front/infrastructure/audio/music_library.dart';
import 'package:front/infrastructure/audio/song_cache.dart';
import 'package:front/infrastructure/audio/soundtrack.dart';
import 'package:http/http.dart' as http;

final soundtrackProvider = Provider<Soundtrack>((ref) {
  MusicMode mode() => ref.read(settingProvider).musicMode;

  final player = AudioPlayer.withoutPosition();
  final adaptive = AdaptiveMusic(load: () async => SoundKit.parse(await rootBundle.load(SoundKit.asset)));
  final music = Soundtrack(
    mode: mode,
    songs: BattleMusic(
      player: player,
      enabled: () => mode() != MusicMode.silence,
      library: MusicLibrary(
        baseUrl: dotenv.env['MUSIC_URL'] ?? MusicLibrary.defaultUrl,
        get: http.get,
        cache: songSource,
      ),
    ),
    adaptive: adaptive,
  );
  final lifecycle = AppLifecycleListener(
    onHide: () => unawaited(music.setHidden(true)),
    onShow: () => unawaited(music.setHidden(false)),
  );

  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(adaptive.stop());
    unawaited(player.dispose());
  });

  return music;
});
