import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/presentation/flame/avatar_painter.dart';
import 'package:front/features/game/presentation/participant_avatars.dart';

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

  group('ParticipantAvatars', () {
    test('stores avatars and marks profiles requested once', () {
      final avatars = ParticipantAvatars();

      expect(avatars.of('p1'), isNull);
      expect(avatars.markRequested('p1'), isTrue);
      expect(avatars.markRequested('p1'), isFalse);

      avatars.set('p1', ProfileAvatar.preset(2));
      expect(avatars.of('p1'), ProfileAvatar.preset(2));
    });
  });
}
