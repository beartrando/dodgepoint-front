import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
    jsonDecode(File('lib/infrastructure/localization/translations/intl_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final container = ProviderContainer();
  final options = container.read(localeOptionsProvider);
  Set<String> keys(String code) => _strings(code).keys.where((k) => !k.startsWith('@')).toSet();

  for (final option in options) {
    test('${option.code}: supported, restored from storage and fully translated', () async {
      expect(S.delegate.isSupported(option.locale), isTrue);
      expect(keys(option.code), keys('en'));

      final stored = ProviderContainer(
        overrides: [localeStorageProvider.overrideWithValue(_StoredLocale(option.code))],
      );
      addTearDown(stored.dispose);
      expect(await stored.read(localeProvider.future), option.locale);
    });
  }

  test('German is available and loads its strings', () async {
    final german = options.firstWhere((o) => o.code == 'de');

    expect((await S.load(german.locale)).play, 'Spielen');
  });
}
