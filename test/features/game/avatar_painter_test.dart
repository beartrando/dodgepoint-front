import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  bool paint(ProfileAvatar? avatar, {double radius = 20}) {
    final recorder = PictureRecorder();
    final painted = AvatarPainter().paint(Canvas(recorder), avatar, const Offset(50, 50), radius, 0.5);
    recorder.endRecording().dispose();
    return painted;
  }

  group('AvatarPainter', () {
    test('paints presets', () {
      for (var i = 1; i <= ProfileAvatar.presetCount; i++) {
        expect(paint(ProfileAvatar.preset(i)), isTrue);
      }
    });

    test('leaves the plain circle without avatar', () {
      expect(paint(null), isFalse);
      expect(paint(ProfileAvatar.none()), isFalse);
    });

    test('does not paint with non-positive radius', () {
      expect(paint(ProfileAvatar.preset(1), radius: 0), isFalse);
    });
  });

  group('ParticipantProfiles', () {
    test('хранит ник и аватарку, профиль запрашивается один раз', () {
      final profiles = ParticipantProfiles();

      expect(profiles.avatarOf('p1'), isNull);
      expect(profiles.nicknameOf('p1'), isNull);
      expect(profiles.markRequested('p1'), isTrue);
      expect(profiles.markRequested('p1'), isFalse);

      profiles.set('p1', avatar: ProfileAvatar.preset(2), nickname: 'bot_07');
      expect(profiles.avatarOf('p1'), ProfileAvatar.preset(2));
      expect(profiles.nicknameOf('p1'), 'bot_07');
    });

    test('не загрузился — повторный запрос не раньше чем через retryAfter', () {
      var now = DateTime(2026, 12, 6, 12);
      final profiles = ParticipantProfiles(now: () => now);

      expect(profiles.markRequested('p1'), isTrue);
      profiles.markFailed('p1');
      expect(profiles.markRequested('p1'), isFalse);

      now = now.add(ParticipantProfiles.retryAfter);
      expect(profiles.markRequested('p1'), isTrue);
      expect(profiles.markRequested('p1'), isFalse);

      profiles.set('p1', avatar: ProfileAvatar.preset(1), nickname: 'neo');
      now = now.add(const Duration(hours: 1));
      expect(profiles.markRequested('p1'), isFalse);
    });
  });
}
