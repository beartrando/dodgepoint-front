import 'package:flutter/material.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/infrastructure/audio/adaptive/pcm_output.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Выбор музыки (TASK-279) — в настройках и у зрителя.
abstract final class MusicModes {
  static List<MusicMode> get available => [
    for (final mode in MusicMode.values)
      if (mode != MusicMode.adaptive || PcmOutput.isSupported) mode,
  ];

  /// Адаптивная там, где её нет, звучит как статичная.
  static MusicMode actual(MusicMode mode) => available.contains(mode) ? mode : MusicMode.static;

  static String name(S s, MusicMode mode) => switch (mode) {
    MusicMode.static => s.musicStatic,
    MusicMode.adaptive => s.musicAdaptive,
    MusicMode.silence => s.musicSilence,
  };

  static IconData icon(MusicMode mode) => switch (mode) {
    MusicMode.static => Icons.music_note,
    MusicMode.adaptive => Icons.graphic_eq,
    MusicMode.silence => Icons.music_off,
  };
}
