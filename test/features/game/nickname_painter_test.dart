import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/flame/nickname_painter.dart';

/// Ник под кружком участника (DODGEPOINT-20).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final painter = NicknamePainter();

  bool paint(String? nickname, {double zoom = 0.5}) {
    final recorder = PictureRecorder();
    final painted = painter.paint(
      Canvas(recorder),
      nickname,
      const Offset(50, 50),
      18,
      0.5,
      zoom,
      const Color(0xFFFFFFFF),
    );
    recorder.endRecording().dispose();
    return painted;
  }

  test('рисует ник', () {
    expect(paint('bot_07'), isTrue);
  });

  test('длинный ник рисуется (обрезается с «…»)', () {
    expect(paint('a_very_long_nick'), isTrue);
  });

  test('профиль ещё не загружен — без подписи', () {
    expect(paint(null), isFalse);
    expect(paint(''), isFalse);
  });

  test('камера без масштаба — без подписи', () {
    expect(paint('bot_07', zoom: 0), isFalse);
  });
}
