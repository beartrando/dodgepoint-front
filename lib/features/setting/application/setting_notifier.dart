import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/setting/setting_domain.dart';
import 'package:front/domain/setting/value_objects/crash_reports_enabled.dart';
import 'package:front/domain/setting/value_objects/effects_sound_enabled.dart';
import 'package:front/domain/setting/value_objects/landscape_enabled.dart';
import 'package:front/domain/setting/value_objects/setting.dart';
import 'package:front/domain/setting/value_objects/sound_enabled.dart';
import 'package:front/domain/setting/value_objects/vibration_enabled.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:front/infrastructure/app/screen_orientation.dart';
import 'package:front/infrastructure/error/crash_reports.dart';

class SettingNotifier extends StateNotifier<Setting> {
  final SettingDomain _settingDomain;
  final SettingStorage? _settingStorage;

  final CrashReports? _crashReports;

  SettingNotifier(this._settingDomain, [this._settingStorage, this._crashReports]) : super(_settingDomain.setting);

  Future<void> setSoundEnabled(bool value) async {
    _settingDomain.setSoundEnabled(SoundEnabled(value));
    state = _settingDomain.setting;
    await _settingStorage?.save(state);
  }

  Future<void> setEffectsSoundEnabled(bool value) async {
    _settingDomain.setEffectsSoundEnabled(EffectsSoundEnabled(value));
    state = _settingDomain.setting;
    await _settingStorage?.save(state);
  }

  Future<void> setVibrationEnabled(bool value) async {
    _settingDomain.setVibrationEnabled(VibrationEnabled(value));
    state = _settingDomain.setting;
    await _settingStorage?.save(state);
  }

  Future<void> setCrashReportsEnabled(bool value) async {
    _settingDomain.setCrashReportsEnabled(CrashReportsEnabled(value));
    state = _settingDomain.setting;
    await _settingStorage?.save(state);
    await _crashReports?.setEnabled(value);
  }

  Future<void> setLandscapeEnabled(bool value) async {
    _settingDomain.setLandscapeEnabled(LandscapeEnabled(value));
    state = _settingDomain.setting;
    await _settingStorage?.save(state);
    await applyScreenOrientation(landscape: value);
  }
}
