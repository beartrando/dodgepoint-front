import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/setting/value_objects/rotating_view.dart';
import 'package:front/domain/setting/value_objects/setting.dart';
import 'package:front/features/setting/infrastructure/setting_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingStorage: вид арены', () {
    test('по умолчанию мир вращается', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SettingStorage(await SharedPreferences.getInstance());

      expect((await storage.load()).rotatingView.value, isTrue);
    });

    test('старые сохранённые настройки без вида читаются как вращающийся мир', () async {
      SharedPreferences.setMockInitialValues({
        'setting': jsonEncode({'soundEnabled': true, 'effectsSoundEnabled': false, 'vibrationEnabled': true}),
      });
      final storage = SettingStorage(await SharedPreferences.getInstance());
      final setting = await storage.load();

      expect(setting.rotatingView.value, isTrue);
      expect(setting.effectsSoundEnabled.value, isFalse);
    });

    test('выбор «север вверху» сохраняется', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SettingStorage(await SharedPreferences.getInstance());

      await storage.save(const Setting.defaultValue().copyWith(rotatingView: const RotatingView(false)));

      expect((await storage.load()).rotatingView.value, isFalse);
    });
  });
}
