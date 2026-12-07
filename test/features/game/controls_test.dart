import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';

void main() {
  group('GameControls', () {
    test('combines stick and keyboard, clamps to unit length', () {
      final controls = GameControls()
        ..leftStick = const Vec2(1, 0)
        ..keyboardMove = const Vec2(0, 1);

      expect(controls.takeIntent().move.length, closeTo(1, 1e-9));
    });

    test('moves relative to the screen when the world is rotated', () {
      // Камера повёрнута на +90°: цель справа в мире, но на экране она вверху.
      final controls = GameControls()..cameraAngle = () => math.pi / 2;
      controls.leftStick = const Vec2(0, -1);

      final move = controls.takeIntent().move;

      // «Вверх» на экране = к цели = +X мира.
      expect(move.x, closeTo(1, 1e-9));
      expect(move.y, closeTo(0, 1e-9));
    });

    test('фокус ушёл — движение и прицел с клавиатуры сброшены, джойстики остаются', () {
      final controls = GameControls()
        ..keyboardMove = const Vec2(1, 0)
        ..keyboardAim = const Vec2(1, 0)
        ..leftStick = const Vec2(0, 1)
        ..rightStick = const Vec2(0, -1);

      controls.releaseKeyboard();
      final intent = controls.takeIntent();

      expect([intent.move.x, intent.move.y], [0, 1]);
      expect([intent.aim.x, intent.aim.y], [0, 1]);
    });

    test('правый стик (DODGEPOINT-37): вбок — поворот, вверх — положительный заряд, вниз — отрицательный', () {
      final controls = GameControls()..cameraAngle = () => math.pi / 2;

      controls.rightStick = const Vec2(0.5, -0.5);
      final up = controls.takeIntent().aim;
      expect(up.x, closeTo(0.5, 1e-9));
      expect(up.y, closeTo(0.5, 1e-9));

      // Правый стик относительно экрана: поворот камеры на него не влияет.
      controls.rightStick = const Vec2(0, 1);
      expect(controls.takeIntent().aim.y, -1);
    });

    test('стик важнее клавиатуры; без стика — стрелки', () {
      final controls = GameControls()..keyboardAim = const Vec2(-1, 0);

      expect(controls.takeIntent().aim.x, -1);

      controls.rightStick = const Vec2(1, 0);
      expect(controls.takeIntent().aim.x, 1);
    });

    test('разовых действий нет: без ввода намерение пустое; сброс снимает и правый стик', () {
      final controls = GameControls();

      expect(controls.takeIntent().isIdle, isTrue);

      controls.rightStick = const Vec2(0, -1);
      controls.reset();

      expect(controls.takeIntent().isIdle, isTrue);
    });
  });
}
