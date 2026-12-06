import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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

  test('смещение выстрела: ← влево, → вправо', () {
    expect(KeyboardBindings.aim({LogicalKeyboardKey.arrowLeft}), -1);
    expect(KeyboardBindings.aim({LogicalKeyboardKey.arrowRight}), 1);
    expect(KeyboardBindings.aim({LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight}), 0);
    expect(KeyboardBindings.aim({LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD}), 0);
  });

  test('дискретные действия', () {
    expect(KeyboardBindings.action(LogicalKeyboardKey.arrowUp), GameKeyAction.nextTarget);
    expect(KeyboardBindings.action(LogicalKeyboardKey.arrowDown), GameKeyAction.nearestTarget);
    expect(KeyboardBindings.action(LogicalKeyboardKey.shiftLeft), GameKeyAction.fire);
    expect(KeyboardBindings.action(LogicalKeyboardKey.shiftRight), GameKeyAction.fire);
    expect(KeyboardBindings.action(LogicalKeyboardKey.space), GameKeyAction.fire);
    expect(KeyboardBindings.action(LogicalKeyboardKey.tab), GameKeyAction.toggleRating);
  });

  test('Esc, Enter и V ничего не делают', () {
    for (final key in [LogicalKeyboardKey.escape, LogicalKeyboardKey.enter, LogicalKeyboardKey.keyV]) {
      expect(KeyboardBindings.action(key), isNull, reason: key.keyLabel);
    }
  });

  test('клавиши движения и прицела не дают дискретных действий', () {
    for (final key in [
      LogicalKeyboardKey.keyW,
      LogicalKeyboardKey.keyA,
      LogicalKeyboardKey.keyS,
      LogicalKeyboardKey.keyD,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    ]) {
      expect(KeyboardBindings.action(key), isNull, reason: key.keyLabel);
    }
  });
}
