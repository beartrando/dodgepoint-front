import 'package:front/domain/setting/value_objects/crash_reports_enabled.dart';
import 'package:front/domain/setting/value_objects/effects_sound_enabled.dart';
import 'package:front/domain/setting/value_objects/landscape_enabled.dart';
import 'package:front/domain/setting/value_objects/sound_enabled.dart';
import 'package:front/domain/setting/value_objects/vibration_enabled.dart';

class Setting {
  final SoundEnabled soundEnabled;
  final EffectsSoundEnabled effectsSoundEnabled;
  final VibrationEnabled vibrationEnabled;
  final CrashReportsEnabled crashReportsEnabled;
  final LandscapeEnabled landscapeEnabled;

  const Setting({
    required this.soundEnabled,
    required this.effectsSoundEnabled,
    required this.vibrationEnabled,
    this.crashReportsEnabled = const CrashReportsEnabled(true),
    this.landscapeEnabled = const LandscapeEnabled(false),
  });

  const Setting.defaultValue()
    : soundEnabled = const SoundEnabled(true),
      effectsSoundEnabled = const EffectsSoundEnabled(true),
      vibrationEnabled = const VibrationEnabled(true),
      crashReportsEnabled = const CrashReportsEnabled(true),
      landscapeEnabled = const LandscapeEnabled(false);

  Setting copyWith({
    SoundEnabled? soundEnabled,
    EffectsSoundEnabled? effectsSoundEnabled,
    VibrationEnabled? vibrationEnabled,
    CrashReportsEnabled? crashReportsEnabled,
    LandscapeEnabled? landscapeEnabled,
  }) {
    return Setting(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      effectsSoundEnabled: effectsSoundEnabled ?? this.effectsSoundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
      landscapeEnabled: landscapeEnabled ?? this.landscapeEnabled,
    );
  }
}
