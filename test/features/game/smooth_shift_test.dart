import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/smooth_shift.dart';

void main() {
  const dt = 1 / 60;

  test('TASK-140: обзор трогается без рывка, доходит за полсекунды–секунду и не перелетает', () {
    final shift = SmoothShift();
    final path = [for (var i = 0; i < 90; i++) shift.update(const Vec2(1, 0), dt).x];

    // Первый кадр — почти на месте: разгон плавный.
    expect(path.first, lessThan(0.01));
    // Скорость сначала растёт.
    expect(path[10] - path[9], greaterThan(path[1] - path[0]));
    expect(path[29], inInclusiveRange(0.4, 0.8));
    expect(path[59], greaterThan(0.9));
    for (var i = 1; i < path.length; i++) {
      expect(path[i], inInclusiveRange(path[i - 1], 1.0));
    }
  });

  test('TASK-140: отпущенный стик — обзор плавно возвращается к игроку', () {
    final shift = SmoothShift();
    for (var i = 0; i < 120; i++) {
      shift.update(const Vec2(0, 1), dt);
    }
    final first = 1 - shift.update(Vec2.zero, dt).y;
    for (var i = 0; i < 120; i++) {
      shift.update(Vec2.zero, dt);
    }

    expect(first, lessThan(0.01));
    expect(shift.value.y, lessThan(0.05));
  });
}
