import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

void main() {
  group('CameraRotation', () {
    test('puts the target straight above the player on screen', () {
      const me = Vec2(100, 100);
      for (final target in const [Vec2(100, 0), Vec2(300, 100), Vec2(100, 400), Vec2(-50, 250), Vec2(170, 20)]) {
        final angle = CameraRotation.targetUpAngle(me, target)!;
        final screen = CameraRotation.worldToScreen(target - me, angle);

        expect(screen.x, closeTo(0, 1e-9), reason: '$target');
        expect(screen.y, lessThan(0), reason: '$target');
      }
    });

    test('has no angle when the target is on the player', () {
      expect(CameraRotation.targetUpAngle(const Vec2(5, 5), const Vec2(5, 5)), isNull);
    });

    test('screen and world conversions are inverse', () {
      const v = Vec2(0.3, -0.7);
      final back = CameraRotation.worldToScreen(CameraRotation.screenToWorld(v, 1.234), 1.234);

      expect(back.x, closeTo(v.x, 1e-9));
      expect(back.y, closeTo(v.y, 1e-9));
    });

    test('DODGEPOINT-38: пружина — по кратчайшей дуге, старт без рывка, без перелёта, ≈ 0.26 с', () {
      // От 170° к −170°: кратчайший путь — через 180°, а не назад через 0.
      final from = 170 * math.pi / 180;
      final to = -170 * math.pi / 180;
      var (a, v) = (from, 0.0);
      final remaining = <double>[];

      for (var i = 0; i < 30; i++) {
        (a, v) = CameraRotation.spring(a, v, to, 1 / 60, 18);
        remaining.add(CameraRotation.normalize(to - a));
      }

      // Первый кадр сдвигает меньше, чем второй: скорость нарастает плавно.
      final first = 20 * math.pi / 180 - remaining[0];
      final second = remaining[0] - remaining[1];
      expect(first, greaterThan(0));
      expect(second, greaterThan(first));
      // Монотонно к цели, без перелёта.
      for (var i = 1; i < remaining.length; i++) {
        expect(remaining[i], lessThanOrEqualTo(remaining[i - 1]));
        expect(remaining[i], greaterThanOrEqualTo(0));
      }
      // За ~0.26 с (16 кадров) пройдено больше 95%.
      expect(remaining[15], lessThan(20 * math.pi / 180 * 0.05));
    });

    test('пружина устойчива при большом шаге', () {
      final (a, _) = CameraRotation.spring(0, 0, 1, 1, 18);

      expect(a, closeTo(1, 1e-3));
    });
  });

  group('CameraTurn (DODGEPOINT-38)', () {
    const step = 1 / 60;

    /// Сколько секунд камера доворачивает на 95% от 0 к 90°.
    double turnTime(CameraTurn turn, String focus) {
      var t = 0.0;
      while (CameraRotation.normalize(math.pi / 2 - turn.update(focus, math.pi / 2, step)) > math.pi / 2 * 0.05) {
        t += step;
      }
      return t;
    }

    test('TASK-167: к первому сопернику — плавно, как к новому, без прыжка', () {
      final first = CameraTurn();
      final fast = CameraTurn()..update('a', 0, step);

      expect(first.update('a', 1.0, step), lessThan(0.05));
      expect(first.isSwitching, isTrue);
      expect(turnTime(CameraTurn(), 'a'), greaterThanOrEqualTo(turnTime(fast, 'a') * 10));
    });

    test('та же цель — быстрое слежение (≈ 0.26 с)', () {
      final turn = CameraTurn()..update('a', 0, step);

      expect(turnTime(turn, 'a'), lessThan(0.3));
      expect(turn.isSwitching, isFalse);
    });

    test('новый соперник — минимум в 10 раз плавнее; довернулась — снова быстро', () {
      final fast = CameraTurn()..update('a', 0, step);
      final slow = CameraTurn()..update('a', 0, step);

      final fastTime = turnTime(fast, 'a');
      final slowTime = turnTime(slow, 'b');

      expect(slowTime, greaterThanOrEqualTo(fastTime * 10));

      for (var i = 0; i < 600 && slow.isSwitching; i++) {
        slow.update('b', math.pi / 2, step);
      }
      expect(slow.isSwitching, isFalse);
      // Дальше за той же целью — быстро: та же b ушла на 90° в сторону.
      var t = 0.0;
      while (slow.update('b', 0, step).abs() > math.pi / 2 * 0.05) {
        t += step;
      }
      expect(t, lessThan(0.3));
    });

    test('врагов нет — угол сохраняется', () {
      final turn = CameraTurn();
      final angle = turn.update('a', 0.5, step);

      expect(turn.update(null, null, step), angle);
    });
  });

  group('CameraRotation: враг камеры', () {
    BattleParticipant p(String id, double x, double y, {ParticipantState state = ParticipantState.active}) =>
        BattleParticipant(
          profileId: id,
          state: state,
          connected: true,
          position: Vec2(x, y),
          velocity: Vec2.zero,
          radius: 18,
          lives: 3,
          invulnerableUntil: null,
          targetId: null,
          aim: Vec2.zero,
        );

    const me = Vec2(0, 0);

    test('ближайший активный враг; себя и выбывших не считает', () {
      final all = [
        p('me', 0, 0),
        p('dead', 10, 0, state: ParticipantState.eliminated),
        p('far', 300, 0),
        p('near', 0, 100),
      ];
      expect(CameraRotation.nearestEnemy(me, 'me', all)?.profileId, 'near');
      expect(CameraRotation.focusEnemy(me, 'me', all)?.profileId, 'near');
    });

    test('врагов нет — null', () {
      expect(CameraRotation.focusEnemy(me, 'me', [p('me', 0, 0)]), isNull);
    });

    test('вверху — текущая цель, даже если ближе кто-то другой', () {
      final all = [p('target', 300, 0), p('close', 0, 20), p('cur', 0, 50)];
      expect(CameraRotation.focusEnemy(me, 'me', all, targetId: 'target', currentId: 'cur')?.profileId, 'target');
    });

    test('цель сменилась — камера переходит на новую', () {
      final all = [p('old', 100, 0), p('next', 0, 400)];
      expect(CameraRotation.focusEnemy(me, 'me', all, targetId: 'next', currentId: 'old')?.profileId, 'next');
    });

    test('цели нет или она выбыла — прежний враг камеры', () {
      final all = [p('dead', 10, 0, state: ParticipantState.eliminated), p('cur', 300, 0), p('close', 0, 20)];
      expect(CameraRotation.focusEnemy(me, 'me', all, currentId: 'cur')?.profileId, 'cur');
      expect(CameraRotation.focusEnemy(me, 'me', all, targetId: 'dead', currentId: 'cur')?.profileId, 'cur');
    });

    test('ни цели, ни прежнего врага — ближайший', () {
      for (final state in [ParticipantState.eliminated, ParticipantState.left]) {
        final all = [p('cur', 50, 0, state: state), p('far', 0, 400), p('near', 0, 200)];
        expect(CameraRotation.focusEnemy(me, 'me', all, currentId: 'cur')?.profileId, 'near', reason: '$state');
      }
      final gone = [p('near', 0, 200)];
      expect(CameraRotation.focusEnemy(me, 'me', gone, targetId: 'x', currentId: 'cur')?.profileId, 'near');
    });

    test('себя целью камера не берёт', () {
      final all = [p('me', 0, 0), p('near', 0, 200)];
      expect(CameraRotation.focusEnemy(me, 'me', all, targetId: 'me')?.profileId, 'near');
    });
  });
}
