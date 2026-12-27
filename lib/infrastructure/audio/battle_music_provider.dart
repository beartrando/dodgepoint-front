import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/audio/battle_music.dart';
import 'package:front/infrastructure/audio/music_library.dart';
import 'package:front/infrastructure/audio/song_cache.dart';
import 'package:http/http.dart' as http;

final battleMusicProvider = Provider<BattleMusic>((ref) {
  final player = AudioPlayer();
  final music = BattleMusic(
    player: player,
    enabled: () => ref.read(settingProvider).soundEnabled.value,
    library: MusicLibrary(
      baseUrl: dotenv.env['MUSIC_URL'] ?? MusicLibrary.defaultUrl,
      get: http.get,
      cache: songSource,
    ),
  );
  final lifecycle = AppLifecycleListener(
    onHide: () => unawaited(music.setHidden(true)),
    onShow: () => unawaited(music.setHidden(false)),
  );

  ref.onDispose(() {
    lifecycle.dispose();
    unawaited(player.dispose());
  });

  return music;
});
