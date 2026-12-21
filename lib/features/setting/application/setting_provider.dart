import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/setting/setting_domain_provider.dart';
import 'package:front/domain/setting/value_objects/setting.dart';
import 'package:front/features/setting/application/setting_notifier.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:front/infrastructure/error/crash_reports.dart';

final settingProvider = StateNotifierProvider<SettingNotifier, Setting>((ref) {
  final settingDomain = ref.watch(settingDomainProvider);
  final settingStorage = ref.watch(settingStorageProvider);

  return SettingNotifier(settingDomain, settingStorage, ref.watch(crashReportsProvider));
});
