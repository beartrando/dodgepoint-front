import 'value_objects/crash_reports_enabled.dart';
import 'value_objects/effects_sound_enabled.dart';
import 'value_objects/landscape_enabled.dart';
import 'value_objects/music_mode.dart';
import 'value_objects/setting.dart';
import 'value_objects/vibration_enabled.dart';

class SettingDomain {
  Setting _setting;

  SettingDomain(this._setting);

  Setting get setting => _setting;

  void setMusicMode(MusicMode value) {
    _setting = _setting.copyWith(musicMode: value);
  }

  void setEffectsSoundEnabled(EffectsSoundEnabled value) {
    _setting = _setting.copyWith(effectsSoundEnabled: value);
  }

  void setVibrationEnabled(VibrationEnabled value) {
    _setting = _setting.copyWith(vibrationEnabled: value);
  }

  void setCrashReportsEnabled(CrashReportsEnabled value) {
    _setting = _setting.copyWith(crashReportsEnabled: value);
  }

  void setLandscapeEnabled(LandscapeEnabled value) {
    _setting = _setting.copyWith(landscapeEnabled: value);
  }
}
