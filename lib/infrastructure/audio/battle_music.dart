import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:front/infrastructure/audio/music_library.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

/// Музыка боя (TASK-254). Песни лежат в хранилище ([MusicLibrary]), какие играют — отмечают в админке.
/// На бой — одна песня по кругу, выбирается по id боя: у всех в бою и у зрителей одна и та же.
/// В следующем бою — другая, если отмечено больше одной. Отметили другие посреди боя (TASK-284) — песня сменится.
class BattleMusic {
  /// Песню не скачать — играет эта, из приложения.
  static const String fallback = 'audio/music/battle.mp3';

  final AudioPlayer _player;
  final bool Function() _enabled;

  final MusicLibrary _library;

  /// Чей экран сейчас играет: экран зрителя (TASK-113) открывается раньше, чем закрывается экран боя.
  Object? _owner;
  String? _battleId;
  List<String> _tracks = const [];
  String? _track;

  /// Песня прошлого боя.
  String? _before;
  Source? _source;

  /// Что загружено в проигрыватель: бой мог смениться, пока приложение свёрнуто.
  Source? _loaded;
  bool _playing = false;
  bool _hidden = false;

  /// Песня заиграла (TASK-309): бой и то, что играет на самом деле, — и запасная. О каждой — один раз.
  void Function(String battleId, String track)? onSong;
  (String, String)? _told;

  /// Команды проигрывателю — строго по очереди.
  Future<void> _queue = Future.value();

  BattleMusic({
    required AudioPlayer player,
    required bool Function() enabled,
    required MusicLibrary library,
  }) : _player = player,
       _enabled = enabled,
       _library = library;

  /// Песня боя; повторный вызов для того же боя с теми же [tracks] ничего не меняет.
  Future<void> play(Object owner, String battleId, List<String> tracks) {
    _owner = owner;
    final sameBattle = battleId == _battleId;
    final sameTracks = sameBattle && listEquals(tracks, _tracks);
    if (!_enabled() || _playing && sameTracks) return _queue;

    final wasPlaying = _playing && sameBattle;
    if (!sameTracks) _tracks = tracks;
    _battleId = battleId;
    _playing = true;

    // Скачивание — вне очереди: остановить и свернуть можно, не дожидаясь его.
    return _load(battleId, _tracks, sameBattle: sameBattle, reuse: sameTracks, wasPlaying: wasPlaying);
  }

  Future<void> _load(String battleId, List<String> tracks, {required bool sameBattle, required bool reuse, required bool wasPlaying}) async {
    if (!reuse || _source == null) {
      if (!sameBattle) {
        _before = _track;
        _source = null;
        // Песня прошлого боя замолкает; в том же бою прежняя играет, пока новая скачивается.
        if (_loaded != null) unawaited(_run(_player.stop));
      }

      String? track;
      Source? source;
      try {
        track = pick(tracks.isEmpty ? await _library.defaultTracks() : tracks, battleId, previous: _before);
        if (track != null) source = await _library.source(track);
      } catch (error) {
        _logger.w('Battle song is not available: $track', error: error);
      }

      // Пока скачивалась, начался другой бой или отметили другие песни.
      if (battleId != _battleId || !identical(tracks, _tracks)) return;
      // Та же песня осталась отмеченной или новую не скачать — играет прежняя.
      if (wasPlaying && _source != null && (source == null || track == _track)) return _queue;
      _track = track;
      _source = source ?? AssetSource(fallback);
    }

    return _run(() async {
      final source = _source;
      if (!_playing || _hidden || battleId != _battleId || source == null) return;
      await _start(source);
    });
  }

  /// Экран закрыт; играет уже другой — не мешаем.
  Future<void> stop(Object owner) {
    if (!identical(owner, _owner)) return _queue;
    _owner = null;
    _playing = false;

    return _run(_player.stop);
  }

  /// Приложение свернули или вернули.
  Future<void> setHidden(bool hidden) {
    if (hidden == _hidden) return _queue;
    _hidden = hidden;

    return _run(() async {
      final source = _source;
      if (!_playing || source == null || hidden != _hidden) return;
      if (hidden) {
        await _player.pause();
      } else if (identical(_loaded, source) && _player.state == PlayerState.paused) {
        await _player.resume();
      } else {
        await _start(source);
      }
    });
  }

  Future<void> _start(Source source) async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(source, volume: 1);
    _loaded = source;

    final song = (_battleId ?? '', source is AssetSource ? source.path.split('/').last : _track ?? '');
    if (song == _told) return;
    _told = song;
    onSong?.call(song.$1, song.$2);
  }

  Future<void> _run(Future<void> Function() command) => _queue = _queue.then((_) async {
    try {
      await command();
    } catch (error) {
      // В браузере play() отменяется (AbortError), если stop вызван до старта воспроизведения.
      _logger.d('Music playback interrupted: $_track', error: error);
    }
  });

  /// Свой хеш: String.hashCode на разных платформах разный.
  static int hash(String battleId) => battleId.codeUnits.fold(7, (hash, unit) => (hash * 31 + unit) % 1000003);

  /// Песня боя [battleId]; та же, что в прошлом бою, — берётся следующая. Песен нет — null.
  static String? pick(List<String> songs, String battleId, {String? previous}) {
    if (songs.isEmpty) return null;

    final tracks = [...songs]..sort();
    final index = hash(battleId) % tracks.length;

    return tracks[index] == previous ? tracks[(index + 1) % tracks.length] : tracks[index];
  }
}
