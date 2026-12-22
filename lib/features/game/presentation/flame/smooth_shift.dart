import 'dart:math' as math;

import 'package:front/features/game/domain/vec2.dart';

/// Плавный сдвиг обзора за правым стиком (TASK-134, TASK-140): два шага сглаживания подряд —
/// сдвиг разгоняется и останавливается без рывка, без перелёта; весь путь — около 4 · [lag].
class SmoothShift {
  SmoothShift({this.lag = 0.2});

  /// Каждый шаг догоняет предыдущий примерно за столько секунд.
  final double lag;

  Vec2 _aim = Vec2.zero;
  Vec2 _value = Vec2.zero;

  Vec2 get value => _value;

  /// Шаг на dt секунд к [target]; возвращает текущий сдвиг.
  Vec2 update(Vec2 target, double dt) {
    final k = 1 - math.exp(-dt / lag);
    _aim = Vec2.lerp(_aim, target, k);
    _value = Vec2.lerp(_value, _aim, k);
    return _value;
  }
}
