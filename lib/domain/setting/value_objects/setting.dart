import 'package:front/domain/setting/value_objects/crash_reports_enabled.dart';
import 'package:front/domain/setting/value_objects/effects_sound_enabled.dart';
import 'package:front/domain/setting/value_objects/landscape_enabled.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/domain/setting/value_objects/vibration_enabled.dart';

class Setting {
  final MusicMode musicMode;
  final EffectsSoundEnabled effectsSoundEnabled;
  final VibrationEnabled vibrationEnabled;
  final CrashReportsEnabled crashReportsEnabled;
  final LandscapeEnabled landscapeEnabled;

  const Setting({
    required this.musicMode,
    required this.effectsSoundEnabled,
    required this.vibrationEnabled,
    this.crashReportsEnabled = const CrashReportsEnabled(true),
    this.landscapeEnabled = const LandscapeEnabled(false),
  });

  const Setting.defaultValue()
    : musicMode = MusicMode.static,
      effectsSoundEnabled = const EffectsSoundEnabled(true),
      vibrationEnabled = const VibrationEnabled(true),
      crashReportsEnabled = const CrashReportsEnabled(true),
      landscapeEnabled = const LandscapeEnabled(false);

  Setting copyWith({
    MusicMode? musicMode,
    EffectsSoundEnabled? effectsSoundEnabled,
    VibrationEnabled? vibrationEnabled,
    CrashReportsEnabled? crashReportsEnabled,
    LandscapeEnabled? landscapeEnabled,
  }) {
    return Setting(
      musicMode: musicMode ?? this.musicMode,
      effectsSoundEnabled: effectsSoundEnabled ?? this.effectsSoundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
      landscapeEnabled: landscapeEnabled ?? this.landscapeEnabled,
    );
  }
}
