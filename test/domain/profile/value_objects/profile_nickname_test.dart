import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_nickname.dart';

void main() {
  group('ProfileNickname', () {
    for (final valid in ['abc', 'SwiftFox', 'a_b-c', 'x' * 16]) {
      test('accepts "$valid"', () {
        expect(ProfileNickname.validate(valid), isNull);
        expect(ProfileNickname(valid).value, valid);
      });
    }

    test('trims', () {
      expect(ProfileNickname('  SwiftFox ').value, 'SwiftFox');
    });

    for (final invalid in ['ab', 'x' * 17, 'Swift Fox', 'Лиса', 'fox!']) {
      test('rejects "$invalid"', () {
        expect(ProfileNickname.validate(invalid), isNotNull);
        expect(() => ProfileNickname(invalid), throwsArgumentError);
      });
    }
  });
}
