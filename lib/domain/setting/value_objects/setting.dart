import 'package:front/domain/setting/value_objects/crash_reports_enabled.dart';
import 'package:front/domain/setting/value_objects/effects_sound_enabled.dart';
import 'package:front/domain/setting/value_objects/sound_enabled.dart';
import 'package:front/domain/setting/value_objects/vibration_enabled.dart';

class Setting {
  final SoundEnabled soundEnabled;
  final EffectsSoundEnabled effectsSoundEnabled;
  final VibrationEnabled vibrationEnabled;
  final CrashReportsEnabled crashReportsEnabled;

  const Setting({
    required this.soundEnabled,
    required this.effectsSoundEnabled,
    required this.vibrationEnabled,
    this.crashReportsEnabled = const CrashReportsEnabled(true),
  });

  const Setting.defaultValue()
    : soundEnabled = const SoundEnabled(true),
      effectsSoundEnabled = const EffectsSoundEnabled(true),
      vibrationEnabled = const VibrationEnabled(true),
      crashReportsEnabled = const CrashReportsEnabled(true);

  Setting copyWith({
    SoundEnabled? soundEnabled,
    EffectsSoundEnabled? effectsSoundEnabled,
    VibrationEnabled? vibrationEnabled,
    CrashReportsEnabled? crashReportsEnabled,
  }) {
    return Setting(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      effectsSoundEnabled: effectsSoundEnabled ?? this.effectsSoundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
    );
  }
}
