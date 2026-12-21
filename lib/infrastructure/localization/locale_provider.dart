import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/localization/locale_options_provider.dart';
import 'package:front/infrastructure/localization/locale_storage_provider.dart';

final localeProvider = FutureProvider<Locale>((ref) async {
  final localeStorage = ref.watch(localeStorageProvider);
  final supported = ref.watch(localeOptionsProvider).map((o) => o.code).toSet();
  final storedLocale = await localeStorage.readLocale();
  final languageCode = switch (storedLocale) {
    'ua' => 'uk',
    'us' => 'en',
    _ when supported.contains(storedLocale) => storedLocale,
    _ => 'en',
  };

  return Locale(languageCode);
});

Future<void> setLocale(WidgetRef ref, Locale locale) async {
  await ref.read(localeStorageProvider).saveLocale(locale.languageCode);
  ref.invalidate(localeProvider);
}
