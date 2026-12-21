import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/localization/country_languages.dart';

class LocaleOption {
  final String code;
  final Locale locale;
  final String emoji;

  /// Название языка на нём самом.
  final String name;

  const LocaleOption(this.code, this.locale, this.emoji, this.name);
}

/// Страна из настроек телефона (регион); null — не указана.
final countryCodeProvider = Provider<String?>(
  (ref) => WidgetsBinding.instance.platformDispatcher.locale.countryCode
      ?.toUpperCase(),
);

/// Языки телефона, от главного к запасным.
final systemLanguagesProvider = Provider<List<String>>(
  (ref) => [
    for (final locale in WidgetsBinding.instance.platformDispatcher.locales)
      locale.languageCode,
  ],
);

/// Язык первого запуска (TASK-123): язык телефона; его в игре нет — язык страны; нет и его — английский.
final openingLanguageProvider = Provider<String>((ref) {
  for (final code in ref.watch(systemLanguagesProvider)) {
    if (_options.any((o) => o.code == code)) return code;
  }

  final country = countryLanguages[ref.watch(countryCodeProvider)];
  return country != null && country.home ? country.codes.first : 'en';
});

/// Порядок в списке (TASK-123): язык страны, затем остальные распространённые в ней,
/// затем по алфавиту — по названию языка на нём самом.
final localeOptionsProvider = Provider<List<LocaleOption>>((ref) {
  final first =
      countryLanguages[ref.watch(countryCodeProvider)]?.codes ??
      const <String>[];
  int rank(LocaleOption o) =>
      first.contains(o.code) ? first.indexOf(o.code) : first.length;

  return [..._options]..sort((a, b) {
    final byCountry = rank(a).compareTo(rank(b));
    return byCountry != 0 ? byCountry : a.name.compareTo(b.name);
  });
});

const List<LocaleOption> _options = [
  LocaleOption('ru', Locale('ru'), '🇷🇺', 'Русский'),
  LocaleOption('uk', Locale('uk'), '🇺🇦', 'Українська'),
  LocaleOption('en', Locale('en'), '🇺🇸', 'English'),
  LocaleOption('de', Locale('de'), '🇩🇪', 'Deutsch'),
  LocaleOption('es', Locale('es'), '🇪🇸', 'Español'),
  LocaleOption('pt', Locale('pt'), '🇧🇷', 'Português'),
  LocaleOption('fr', Locale('fr'), '🇫🇷', 'Français'),
  LocaleOption('it', Locale('it'), '🇮🇹', 'Italiano'),
  LocaleOption('pl', Locale('pl'), '🇵🇱', 'Polski'),
  LocaleOption('tr', Locale('tr'), '🇹🇷', 'Türkçe'),
  LocaleOption('id', Locale('id'), '🇮🇩', 'Indonesia'),
  LocaleOption('vi', Locale('vi'), '🇻🇳', 'Tiếng Việt'),
  LocaleOption('th', Locale('th'), '🇹🇭', 'ไทย'),
  LocaleOption('ja', Locale('ja'), '🇯🇵', '日本語'),
  LocaleOption('ko', Locale('ko'), '🇰🇷', '한국어'),
  LocaleOption('zh', Locale('zh'), '🇨🇳', '简体中文'),
  LocaleOption('hi', Locale('hi'), '🇮🇳', 'हिन्दी'),
  LocaleOption('ar', Locale('ar'), '🇸🇦', 'العربية'),
];
