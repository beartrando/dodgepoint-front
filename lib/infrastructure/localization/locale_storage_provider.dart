import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/localization/locale_options_provider.dart';
import 'package:front/infrastructure/localization/locale_storage.dart';

final localeStorageProvider = Provider<LocaleStorage>((ref) {
  return LocaleStorage(ref.watch(openingLanguageProvider));
});
