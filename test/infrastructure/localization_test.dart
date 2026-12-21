import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/localization/country_languages.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/localization/locale_options_provider.dart';
import 'package:front/infrastructure/localization/locale_provider.dart';
import 'package:front/infrastructure/localization/locale_storage.dart';
import 'package:front/infrastructure/localization/locale_storage_provider.dart';

class _StoredLocale extends LocaleStorage {
  final String code;

  _StoredLocale(this.code) : super('en');

  @override
  Future<String> readLocale() async => code;
}

Map<String, dynamic> _strings(String code) =>
    jsonDecode(
          File(
            'lib/infrastructure/localization/translations/intl_$code.arb',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  final options = container.read(localeOptionsProvider);
  Set<String> keys(String code) =>
      _strings(code).keys.where((k) => !k.startsWith('@')).toSet();

  for (final option in options) {
    test(
      '${option.code}: supported, restored from storage and fully translated',
      () async {
        expect(S.delegate.isSupported(option.locale), isTrue);
        expect(keys(option.code), keys('en'));

        final stored = ProviderContainer(
          overrides: [
            localeStorageProvider.overrideWithValue(_StoredLocale(option.code)),
          ],
        );
        addTearDown(stored.dispose);
        expect(await stored.read(localeProvider.future), option.locale);
      },
    );
  }

  test('German is available and loads its strings', () async {
    final german = options.firstWhere((o) => o.code == 'de');

    expect((await S.load(german.locale)).play, 'Spielen');
  });

  ProviderContainer inCountry(
    String? country, {
    List<String> system = const [],
  }) {
    final c = ProviderContainer(
      overrides: [
        countryCodeProvider.overrideWithValue(country),
        systemLanguagesProvider.overrideWithValue(system),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  // Язык страны, затем распространённые в ней, затем по алфавиту (TASK-123).
  for (final (country, order, opening) in const [
    (
      'UA',
      [
        'uk',
        'ru',
        'de',
        'en',
        'es',
        'fr',
        'id',
        'it',
        'pl',
        'pt',
        'vi',
        'tr',
        'ar',
        'hi',
        'th',
        'ja',
        'zh',
        'ko',
      ],
      'uk',
    ),
    ('US', ['en', 'es', 'de'], 'en'),
    ('CH', ['de', 'en', 'fr', 'it', 'es'], 'de'),
    ('TW', ['zh', 'de'], 'zh'),
    // Своего языка у нас нет — открываем на английском.
    ('NL', ['en', 'de', 'fr', 'es'], 'en'),
    ('LT', ['ru', 'en', 'de', 'es'], 'en'),
    // Страна не указана или таких языков нет — просто по алфавиту.
    (
      null,
      ['de', 'en', 'es', 'fr', 'id', 'it', 'pl', 'pt', 'vi', 'tr', 'ru', 'uk'],
      'en',
    ),
    ('XX', ['de', 'en'], 'en'),
  ]) {
    test('$country: порядок языков и язык первого запуска', () {
      final c = inCountry(country);
      final codes = c.read(localeOptionsProvider).map((o) => o.code).toList();

      expect(codes.take(order.length), order);
      expect(codes.toSet().length, 18);
      expect(c.read(openingLanguageProvider), opening);
      expect(c.read(localeStorageProvider).defaultLocale, opening);
    });
  }

  test('первый запуск — на языке телефона, порядок списка — по стране', () {
    final russianInUkraine = inCountry('UA', system: ['ru', 'uk']);
    expect(russianInUkraine.read(openingLanguageProvider), 'ru');
    expect(russianInUkraine.read(localeOptionsProvider).first.code, 'uk');

    // Главного языка телефона в игре нет — запасной, нет и его — язык страны.
    expect(
      inCountry('CH', system: ['nl', 'fr']).read(openingLanguageProvider),
      'fr',
    );
    expect(inCountry('CH', system: ['rm']).read(openingLanguageProvider), 'de');
    expect(inCountry('NL', system: ['nl']).read(openingLanguageProvider), 'en');
  });

  test('в таблице стран — только языки, которые есть в игре', () {
    final codes = options.map((o) => o.code).toSet();

    for (final MapEntry(:key, :value) in countryLanguages.entries) {
      expect(codes.containsAll(value.codes), isTrue, reason: key);
      expect(value.codes, isNotEmpty, reason: key);
    }
  });
}
