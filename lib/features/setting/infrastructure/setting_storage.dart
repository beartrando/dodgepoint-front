import 'dart:convert';

import 'package:front/domain/setting/value_objects/crash_reports_enabled.dart';
import 'package:front/domain/setting/value_objects/effects_sound_enabled.dart';
import 'package:front/domain/setting/value_objects/landscape_enabled.dart';
import 'package:front/domain/setting/value_objects/music_mode.dart';
import 'package:front/domain/setting/value_objects/setting.dart';
import 'package:front/domain/setting/value_objects/vibration_enabled.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingStorage {
  static const _key = 'setting';

  final SharedPreferences _preferences;

  SettingStorage(this._preferences);

  Future<Setting> load() async {
    final value = _preferences.getString(_key);

    if (value == null) {
      return Setting.defaultValue();
    }

    final json = jsonDecode(value) as Map<String, dynamic>;

    return Setting(
      // До TASK-279 был только выключатель звука.
      musicMode:
          MusicMode.values.asNameMap()[json['musicMode']] ??
          (json['soundEnabled'] == false ? MusicMode.silence : MusicMode.static),
      effectsSoundEnabled: EffectsSoundEnabled(json['effectsSoundEnabled'] as bool),
      vibrationEnabled: VibrationEnabled(json['vibrationEnabled'] as bool),
      // Нет в настройках, сохранённых до TASK-94.
      crashReportsEnabled: CrashReportsEnabled(json['crashReportsEnabled'] as bool? ?? true),
      // Нет в настройках, сохранённых до TASK-117.
      landscapeEnabled: LandscapeEnabled(json['landscapeEnabled'] as bool? ?? false),
    );
  }

  Future<void> save(Setting setting) async {
    await _preferences.setString(
      _key,
      jsonEncode({
        'musicMode': setting.musicMode.name,
        'effectsSoundEnabled': setting.effectsSoundEnabled.value,
        'vibrationEnabled': setting.vibrationEnabled.value,
        'crashReportsEnabled': setting.crashReportsEnabled.value,
        'landscapeEnabled': setting.landscapeEnabled.value,
      }),
    );
  }
}
