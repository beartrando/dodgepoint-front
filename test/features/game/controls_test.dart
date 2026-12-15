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
      expect([intent.aim.x, intent.aim.y], [0, -1]);
    });

    test('TASK-57: правый стик — направление стрельбы относительно экрана, в мир — по углу камеры', () {
      // Камера повёрнута на +90°: «вверх» на экране = +X мира (как у движения).
      final controls = GameControls()..cameraAngle = () => math.pi / 2;

      controls.rightStick = const Vec2(0, -1);
      final up = controls.takeIntent().aim;
      expect(up.x, closeTo(1, 1e-9));
      expect(up.y, closeTo(0, 1e-9));

      controls.rightStick = const Vec2(-0.6, 0);
      final left = controls.takeIntent().aim;
      expect(left.x, closeTo(0, 1e-9));
      expect(left.y, closeTo(-0.6, 1e-9));
    });

    test('TASK-57: стик в мёртвой зоне (например, при тапе «взять») — направления нет, автоприцел', () {
      final controls = GameControls()..rightStick = const Vec2(0.1, -0.1);

      expect(controls.takeIntent().aim, Vec2.zero);
    });

    test('стик важнее клавиатуры; без стика — стрелки', () {
      var now = 0;
      final controls = GameControls(nowMs: () => now)..keyboardAim = const Vec2(-1, 0);

      now = 1000;
      expect(controls.takeIntent().aim.x, -1);

      controls.rightStick = const Vec2(1, 0);
      expect(controls.takeIntent().aim.x, 1);
    });

    test('DODGEPOINT-38: стрелки плавно: упор за 0.6 с, отпустил — в центр за 0.2 с, ↑ — вверх экрана', () {
      var now = 0;
      final controls = GameControls(nowMs: () => now)..keyboardAim = const Vec2(-1, -1);
      final x = <double>[];
      final y = <double>[];

      for (var t = 100; t <= 800; t += 100) {
        now = t;
        final aim = controls.takeIntent().aim;
        x.add(aim.x);
        y.add(aim.y);
      }

      // Каждые 100 мс — на 1/6 ближе к упору; дальше упора не идёт. Длина ≤ 1.
      expect(x[0], closeTo(-1 / 6, 1e-9));
      expect(x[2], closeTo(-0.5, 1e-9));
      expect(x.last, closeTo(-Vec2(1, 1).clampLength(1).x, 1e-9));
      expect(y[2], closeTo(-0.5, 1e-9)); // ↑ — вверх экрана (−y), без поворота камеры совпадает с миром

      controls.keyboardAim = Vec2.zero;
      now = 900;
      expect(controls.takeIntent().isIdle, isFalse); // возвращается, а не прыгает в центр
      now = 1000;
      expect(controls.takeIntent().isIdle, isTrue);
    });

    test('смена стороны: ← после → сначала возвращает к центру быстро, дальше разгон', () {
      var now = 0;
      final controls = GameControls(nowMs: () => now)..keyboardAim = const Vec2(1, 0);

      now = 600;
      expect(controls.takeIntent().aim.x, 1);

      controls.keyboardAim = const Vec2(-1, 0);
      now = 800;
      expect(controls.takeIntent().aim.x, closeTo(0, 1e-9));
      now = 900;
      expect(controls.takeIntent().aim.x, closeTo(-1 / 6, 1e-9));
    });

    test('разовых действий нет: без ввода намерение пустое; сброс снимает и правый стик', () {
      final controls = GameControls();

      expect(controls.takeIntent().isIdle, isTrue);

      controls.rightStick = const Vec2(0, -1);
      controls.reset();

      expect(controls.takeIntent().isIdle, isTrue);
    });
      test('DODGEPOINT-38: тап «взять» — в ближайшем намерении один раз, сразу зовёт onPick; сброс снимает', () {
      var picks = 0;
      final controls = GameControls()..onPick = () => picks++;

      controls.requestPick();

      expect(picks, 1);
      expect(controls.takeIntent().pick, isTrue);
      expect(controls.takeIntent().pick, isFalse);

      controls.requestPick();
      controls.reset();

      expect(controls.takeIntent().isIdle, isTrue);
    });
  });
}
