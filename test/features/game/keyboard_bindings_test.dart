import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/keyboard_bindings.dart';

/// Раскладка клавиатуры на экране битвы.
void main() {
  group('движение — WASD', () {
    test('направления', () {
      final cases = {
        LogicalKeyboardKey.keyW: [0, -1],
        LogicalKeyboardKey.keyS: [0, 1],
        LogicalKeyboardKey.keyA: [-1, 0],
        LogicalKeyboardKey.keyD: [1, 0],
      };
      for (final e in cases.entries) {
        final v = KeyboardBindings.move({e.key});
        expect([v.x, v.y], e.value, reason: e.key.keyLabel);
      }
    });

    test('диагональ нормирована, противоположные гасят друг друга', () {
      expect(KeyboardBindings.move({LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyD}).length, closeTo(1, 1e-9));
      final v = KeyboardBindings.move({LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD});
      expect([v.x, v.y], [0, 0]);
    });

    test('стрелки не двигают', () {
      final v = KeyboardBindings.move({LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowLeft});
      expect([v.x, v.y], [0, 0]);
    });
  });

  test('стрелки — правый стик (DODGEPOINT-37): ←/→ поворот, ↑/↓ заряд (экранные оси)', () {
    Vec2 aim(Set<LogicalKeyboardKey> keys) => KeyboardBindings.aim(keys);

    expect(aim({LogicalKeyboardKey.arrowLeft}).x, -1);
    expect(aim({LogicalKeyboardKey.arrowRight}).x, 1);
    expect(aim({LogicalKeyboardKey.arrowUp}).y, -1);
    expect(aim({LogicalKeyboardKey.arrowDown}).y, 1);
    expect(aim({LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowRight}).length, closeTo(1, 1e-9));
    expect(aim({LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight}).x, 0);
    expect(aim({LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD}), Vec2.zero);
  });

  test('дискретные действия: Tab — рейтинг, пробел — выстрел (TASK-248)', () {
    expect(
      KeyboardBindings.action(LogicalKeyboardKey.tab),
      GameKeyAction.toggleRating,
    );
    expect(
      KeyboardBindings.action(LogicalKeyboardKey.space),
      GameKeyAction.fire,
    );
    expect(
      KeyboardBindings.fire({
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.keyW,
      }),
      isTrue,
    );
    expect(KeyboardBindings.fire({LogicalKeyboardKey.keyW}), isFalse);
    for (final key in [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.keyW,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
    ]) {
      expect(KeyboardBindings.action(key), isNull, reason: key.keyLabel);
    }
  });
}
