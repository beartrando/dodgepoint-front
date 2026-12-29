import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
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

    test(
      'фокус ушёл — движение и обзор с клавиатуры сброшены, джойстики остаются',
      () {
        final controls = GameControls(nowMs: () => 0)
          ..swordsman = (() => true)
          ..keyboardMove = const Vec2(1, 0)
          ..keyboardAim = const Vec2(1, 0)
          ..leftStick = const Vec2(0, 1)
          ..rightStick = const Vec2(0, -1);

        controls.releaseKeyboard();
        final intent = controls.takeIntent();

        expect([intent.move.x, intent.move.y], [0, 1]);
        expect(controls.viewShift, const Vec2(0, -1));
      },
    );

    test(
      'стрелки — сдвиг обзора мечника, плавно: упор за 0.6 с, отпустил — в центр за 0.2 с (DODGEPOINT-38)',
      () {
        var now = 0;
        final controls = GameControls(nowMs: () => now)
          ..swordsman = (() => true)
          ..keyboardAim = const Vec2(-1, 0);

        now = 300;
        expect(controls.viewShift.x, closeTo(-0.5, 1e-9));
        now = 800;
        expect(controls.viewShift.x, -1);

        controls.keyboardAim = Vec2.zero;
        now = 900;
        expect(controls.viewShift.x, closeTo(-0.5, 1e-9));
        now = 1000;
        expect(controls.viewShift, Vec2.zero);
      },
    );

    test('TASK-258: правый стик и стрелки — броня в координатах арены; отпустил — стоит; у мечника не уходит', () {
      var now = 0;
      final controls = GameControls(nowMs: () => now)
        ..cameraAngle = (() => math.pi / 2)
        ..rightStick = const Vec2(1, 0);

      final armor = controls.takeIntent().armor;
      final world = CameraRotation.screenToWorld(const Vec2(1, 0), math.pi / 2);
      expect([armor.x, armor.y], [closeTo(world.x, 1e-9), closeTo(world.y, 1e-9)]);

      controls.rightStick = const Vec2(0.1, 0);
      expect(controls.takeIntent().isIdle, isTrue);

      controls
        ..rightStick = Vec2.zero
        ..cameraAngle = (() => 0)
        ..keyboardAim = const Vec2(0, -1);
      now = 1000;
      expect(controls.takeIntent().armor.y, closeTo(-1, 1e-9));

      controls.swordsman = () => true;
      expect(controls.takeIntent().isIdle, isTrue);
    });

    test('TASK-280: карта поворачивается — броня едет с ней, пока стик не двинут', () {
      var angle = 0.0;
      final controls = GameControls()
        ..cameraAngle = (() => angle)
        ..rightStick = const Vec2(1, 0);
      double armor() {
        final a = controls.takeIntent().armor;
        return math.atan2(a.y, a.x);
      }

      expect(armor(), closeTo(0, 1e-9));
      angle = 1;
      expect(armor(), closeTo(0, 1e-9));
      // Палец дрогнул — броня чуть сдвинулась, а не прыгнула за экраном.
      controls.rightStick = const Vec2(1, 0).rotated(0.05);
      expect(armor(), closeTo(0.05, 1e-9));
      // Двинули стик — броня там, куда он указывает на экране.
      controls.rightStick = const Vec2(0, 1);
      expect(armor(), closeTo(math.pi / 2 + 1, 1e-9));
      // Отпустили и взяли снова — тоже по экрану.
      controls.rightStick = Vec2.zero;
      expect(controls.takeIntent().isIdle, isTrue);
      angle = 0.5;
      controls.rightStick = const Vec2(0, 1);
      expect(armor(), closeTo(math.pi / 2 + 0.5, 1e-9));
      // Движение по-прежнему относительно экрана.
      controls.leftStick = const Vec2(1, 0);
      final move = controls.takeIntent().move;
      expect(math.atan2(move.y, move.x), closeTo(0.5, 1e-9));
    });

    test('без ввода намерение пустое; сброс отпускает стик', () {
      final controls = GameControls();
      expect(controls.takeIntent().isIdle, isTrue);

      controls
        ..rightStick = const Vec2(1, 0)
        ..reset();
      expect(controls.takeIntent().isIdle, isTrue);
    });
    test(
      'DODGEPOINT-38: тап «взять» — в ближайшем намерении один раз, сразу зовёт onPick; сброс снимает',
      () {
        var picks = 0;
        final controls = GameControls()..onPick = () => picks++;

        controls.requestPick();

        expect(picks, 1);
        expect(controls.takeIntent().pick, isTrue);
        expect(controls.takeIntent().pick, isFalse);

        controls.requestPick();
        controls.reset();

        expect(controls.takeIntent().isIdle, isTrue);
      },
    );
  });
}
