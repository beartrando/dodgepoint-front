import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocaleOption {
  final String code;
  final Locale locale;
  final String emoji;

  /// Название языка на нём самом.
  final String name;

  const LocaleOption(this.code, this.locale, this.emoji, this.name);
}

final localeOptionsProvider = Provider<List<LocaleOption>>((ref) {
  return const [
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
});
