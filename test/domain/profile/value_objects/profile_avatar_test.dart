import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';

void main() {
  final hash = 'a' * 64;

  group('ProfileAvatar', () {
    test('none', () {
      final avatar = ProfileAvatar('');
      expect(avatar.isNone, isTrue);
      expect(avatar.presetIndex, isNull);
      expect(avatar.gravatarUrl(), isNull);
    });

    test('preset', () {
      final avatar = ProfileAvatar('preset:3');
      expect(avatar.presetIndex, 3);
      expect(avatar.isGravatar, isFalse);
      expect(ProfileAvatar.preset(3), avatar);
    });

    test('gravatar builds url from hash', () {
      final avatar = ProfileAvatar('gravatar:$hash');
      expect(avatar.isGravatar, isTrue);
      expect(avatar.gravatarHash, hash);
      expect(
        avatar.gravatarUrl(size: 64),
        'https://gravatar.com/avatar/$hash?s=64&d=identicon',
      );
    });

    for (final invalid in [
      'preset:0',
      'preset:5',
      'gravatar',
      'gravatar:${'a' * 63}',
      'http://x/y.png',
    ]) {
      test('rejects "$invalid"', () {
        expect(() => ProfileAvatar(invalid), throwsArgumentError);
      });
    }
  });
}
