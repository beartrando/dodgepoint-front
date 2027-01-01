import 'dart:async';

import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/infrastructure/audio/adaptive/adaptive_music.dart';
import 'package:front/infrastructure/audio/adaptive/score.dart';
import 'package:front/infrastructure/audio/battle_music.dart';

/// Музыка боя по выбору в настройках (TASK-279): песня из хранилища, адаптивная или тишина.
class Soundtrack {
  final MusicMode Function() _mode;
  final BattleMusic _songs;
  final AdaptiveMusic _adaptive;

  /// Чей экран сейчас играет: экран зрителя (TASK-113) открывается раньше, чем закрывается экран боя.
  Object? _owner;

  /// Последний [play] этого экрана.
  (String, List<String>)? _battle;

  /// Бой, под который играет адаптивная; null — она молчит.
  String? _battleId;

  /// Адаптивная не запустилась: в этом бою играют песни.
  bool _fellBack = false;

  Soundtrack({required MusicMode Function() mode, required BattleMusic songs, required AdaptiveMusic adaptive})
    : _mode = mode,
      _songs = songs,
      _adaptive = adaptive;

  /// Кому сообщать, какая песня заиграла (TASK-309): бой и песня.
  set onSong(void Function(String battleId, String track)? listener) => _songs.onSong = listener;

  /// Повторный вызов для того же боя с теми же песнями ничего не меняет.
  Future<void> play(Object owner, String battleId, List<String> tracks) async {
    _owner = owner;
    _battle = (battleId, tracks);
    if (_mode() != MusicMode.adaptive) return _songs.play(owner, battleId, tracks);
    if (battleId == _battleId) return _fellBack ? _songs.play(owner, battleId, tracks) : null;

    _battleId = battleId;
    _fellBack = false;
    final started = await _adaptive.start(BattleMusic.hash(battleId));
    // Не получилось — играет песня, если бой ещё идёт.
    if (!started && identical(owner, _owner) && battleId == _battleId) {
      _fellBack = true;
      return _songs.play(owner, battleId, tracks);
    }
  }

  void setHeat(Object owner, Heat heat) {
    if (identical(owner, _owner)) _adaptive.heat = heat;
  }

  /// Настройку сменили посреди боя (TASK-288): прежняя музыка замолкает, играет выбранная.
  Future<void> modeChanged() async {
    final (owner, battle) = (_owner, _battle);
    if (owner == null || battle == null) return;
    await stop(owner);
    // Пока замолкала, открыли другой экран.
    if (_owner == null) await play(owner, battle.$1, battle.$2);
  }

  /// Экран закрыт; играет уже другой — не мешаем.
  Future<void> stop(Object owner) async {
    if (!identical(owner, _owner)) return;
    _owner = null;
    _battleId = null;
    await Future.wait([_songs.stop(owner), _adaptive.stop()]);
  }

  /// Приложение свернули или вернули.
  Future<void> setHidden(bool hidden) => Future.wait([_songs.setHidden(hidden), _adaptive.setPaused(hidden)]);
}
