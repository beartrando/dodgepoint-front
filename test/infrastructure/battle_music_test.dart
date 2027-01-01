import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/audio/battle_music.dart';
import 'package:front/infrastructure/audio/music_library.dart';
import 'package:front/infrastructure/audio/song_cache_io.dart';
import 'package:http/http.dart' as http;

class _FakePlayer implements AudioPlayer {
  final log = <String>[];

  @override
  PlayerState state = PlayerState.stopped;

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async => log.add(releaseMode.name);

  @override
  Future<void> play(Source source, {double? volume, double? balance, AudioContext? ctx, Duration? position, PlayerMode? mode}) async {
    state = PlayerState.playing;
    log.add(switch (source) {
      AssetSource(:final path) => path,
      UrlSource(:final url) => url,
      _ => '$source',
    });
  }

  @override
  Future<void> stop() async {
    state = PlayerState.stopped;
    log.add('stop');
  }

  @override
  Future<void> pause() async {
    state = PlayerState.paused;
    log.add('pause');
  }

  @override
  Future<void> resume() async {
    state = PlayerState.playing;
    log.add('resume');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const songs = ['vikings/a-1', 'vikings/b-1', 'vikings/c-1'];
  const base = 'https://media.test/music';
  final ids = [for (var i = 0; i < 60; i++) 'battle-$i'];
  final list = jsonEncode({
    'albums': [
      {'name': 'main', 'title': 'Основной', 'tracks': [{'id': 'main/battle-1', 'title': 'Битва'}]},
      {'name': 'vikings', 'title': 'Викинги', 'tracks': [for (final id in songs) {'id': id, 'title': id}]},
    ],
  });

  late _FakePlayer player;
  late BattleMusic music;
  late List<String> requests;
  final screen = Object();
  var enabled = true;
  var online = true;
  Completer<void>? slow;

  MusicLibrary library() => MusicLibrary(
    baseUrl: base,
    get: (url) async {
      requests.add('$url');
      if (!online) throw http.ClientException('offline');
      return http.Response.bytes(utf8.encode(list), 200);
    },
    cache: (track, url, download) async {
      await slow?.future;
      if (!online) throw http.ClientException('offline');
      return UrlSource('$url');
    },
  );

  setUp(() {
    enabled = online = true;
    slow = null;
    requests = [];
    player = _FakePlayer();
    music = BattleMusic(player: player, enabled: () => enabled, library: library());
  });

  test('every chosen song gets played, only they', () {
    expect({for (final id in ids) BattleMusic.pick(songs, id)}, songs.toSet());
    expect(BattleMusic.pick(const [], 'x'), isNull);
    expect(BattleMusic.pick(const ['main/battle-1'], 'x', previous: 'main/battle-1'), 'main/battle-1');
  });

  test('chosen songs are played from the storage without asking for the list', () async {
    await music.play(screen, 'one', const ['main/battle-1']);
    expect(player.log, ['loop', '$base/main/battle-1.mp3']);
    expect(requests, isEmpty);
  });

  test('nothing chosen: the default album; the list is asked once', () async {
    await music.play(screen, 'one', const []);
    await music.play(screen, 'two', const []);
    expect(player.log.where((line) => line.startsWith('$base/vikings/')), hasLength(2));
    expect(requests, ['$base/albums.json']);
  });

  test('storage is not available: the song of the app, the next battle tries again', () async {
    online = false;
    await music.play(screen, 'one', const []);
    expect(player.log.last, BattleMusic.fallback);
    online = true;
    await music.play(screen, 'two', const []);
    expect(player.log.last, startsWith(base));
  });

  test('TASK-309: о заигравшей песне сообщается один раз, и о запасной', () async {
    final told = <(String, String)>[];
    music.onSong = (battleId, track) => told.add((battleId, track));
    await music.play(screen, 'one', const ['main/battle-1']);
    await music.play(screen, 'one', const ['main/battle-1']);
    await music.setHidden(true);
    await music.setHidden(false);
    expect(told, [('one', 'main/battle-1')]);

    await music.play(screen, 'one', const ['vikings/a-1']);
    online = false;
    await music.play(screen, 'two', const ['vikings/b-1']);
    expect(told.skip(1), [('one', 'vikings/a-1'), ('two', 'battle.mp3')]);

    enabled = false;
    await music.play(screen, 'three', const ['main/battle-1']);
    expect(told, hasLength(3));
  });

  test('left the battle or started another one while the song was loading', () async {
    slow = Completer();
    final first = music.play(screen, 'one', const ['main/battle-1']);
    final second = music.play(screen, 'two', const ['vikings/a-1']);
    slow!.complete();
    await Future.wait([first, second]);
    expect(player.log.where((line) => line.startsWith(base)), ['$base/vikings/a-1.mp3']);

    slow = Completer();
    final third = music.play(screen, 'three', const ['main/battle-1']);
    await music.stop(screen);
    slow!.complete();
    await third;
    expect(player.log.last, 'stop');
  });

  test('song is downloaded once; a failed download leaves nothing behind', () async {
    final directory = await Directory.systemTemp.createTemp('songs');
    addTearDown(() => directory.delete(recursive: true));
    final url = Uri.parse('$base/vikings/a-1.mp3');
    var downloads = 0;
    Future<http.Response> download() async {
      downloads++;
      return http.Response.bytes([1, 2, 3], 200);
    }

    await expectLater(songSource('vikings/a-1', url, () => throw http.ClientException('offline'), directory: directory), throwsException);
    final source = await songSource('vikings/a-1', url, download, directory: directory) as DeviceFileSource;
    await songSource('vikings/a-1', url, download, directory: directory);
    expect(downloads, 1);
    expect(await File(source.path).readAsBytes(), [1, 2, 3]);
  });

  test('a strange name from the server is not a path', () {
    expect(() => library().source('../../secret'), throwsFormatException);
  });

  test('the song never repeats in the next battle', () {
    String? previous;
    for (final id in ids) {
      final track = BattleMusic.pick(songs, id, previous: previous);
      expect(track, isNot(previous));
      previous = track;
    }
  });

  test('one looped song per battle, another one in the next battle', () async {
    await music.play(screen, 'one', songs);
    await music.play(screen, 'one', songs);
    expect(player.log, hasLength(2));
    expect(player.log.first, 'loop');

    await music.play(screen, 'two', songs);
    expect(player.log.skip(2).take(2), ['stop', 'loop']);
    expect(player.log[4], isNot(player.log[1]));
  });

  test('other songs chosen during the battle (TASK-284): the song changes once, without silence', () async {
    await music.play(screen, 'one', const ['main/battle-1']);
    slow = Completer();
    final change = music.play(screen, 'one', const ['raid/a-1']);
    unawaited(music.play(screen, 'one', const ['raid/a-1']));
    expect(player.log, hasLength(2));
    slow!.complete();
    await change;
    expect(player.log.skip(2), ['loop', '$base/raid/a-1.mp3']);

    // Прежняя осталась отмеченной и выпала снова — не прерывается.
    await music.play(screen, 'one', const ['raid/a-1', 'raid/a-1']);
    expect(player.log, hasLength(4));

    online = false;
    await music.play(screen, 'one', const ['raid/b-1']);
    expect(player.log, hasLength(4));

    online = true;
    await music.play(screen, 'one', const []);
    expect(player.log.last, startsWith('$base/vikings/'));
  });

  test('songs changed twice while loading: the last choice wins', () async {
    slow = Completer();
    final loads = [for (final song in ['main/battle-1', 'raid/a-1', 'raid/b-1']) music.play(screen, 'one', [song])];
    slow!.complete();
    await Future.wait(loads);
    expect(player.log.where((line) => line.startsWith(base)), ['$base/raid/b-1.mp3']);
  });

  test('the closing battle screen does not stop the music of the spectator screen', () async {
    final battle = Object(), spectator = Object();
    await music.play(battle, 'one', songs);
    await music.play(spectator, 'one', songs);
    await music.stop(battle);
    expect(player.log, isNot(contains('stop')));
    await music.stop(spectator);
    expect(player.log.last, 'stop');
  });

  test('coming back to the same battle plays the same song', () async {
    await music.play(screen, 'one', songs);
    await music.stop(screen);
    await music.play(screen, 'one', songs);
    expect(player.log.last, player.log[1]);
  });

  test('hidden app pauses the music, also when the battle starts while hidden', () async {
    await music.play(screen, 'one', songs);
    await music.setHidden(true);
    await music.setHidden(false);
    expect(player.log.skip(2), ['pause', 'resume']);

    await music.setHidden(true);
    await music.play(screen, 'two', songs);
    expect(player.log.last, 'stop');
    await music.setHidden(false);
    expect(player.log.last, startsWith(base));
    expect(player.log.last, isNot(player.log[1]));
  });

  test('music is off in the settings', () async {
    enabled = false;
    await music.play(screen, 'one', songs);
    expect(player.log, isEmpty);
  });
}
