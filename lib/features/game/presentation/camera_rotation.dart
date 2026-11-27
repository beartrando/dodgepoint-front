import 'dart:math' as math;

import 'package:front/features/game/domain/vec2.dart';

/// Поворот камеры «цель всегда вверху». Камера Flame отображает мир как
/// `экран = R(−angle) · мир`, поэтому угол камеры = направление на цель + π/2.
class CameraRotation {
  const CameraRotation._();

  /// Угол камеры, при котором [to] оказывается строго над [from];
  /// null, если точки совпадают (направления нет).
  static double? targetUpAngle(Vec2 from, Vec2 to) {
    final d = to - from;
    if (d.lengthSquared < 1e-9) return null;
    return math.atan2(d.y, d.x) + math.pi / 2;
  }

  /// Плавное приближение [current] к [desired] по кратчайшей дуге:
  /// экспоненциальное сглаживание с постоянной времени [tau] секунд.
  static double smooth(double current, double desired, double dt, double tau) {
    final diff = normalize(desired - current);
    if (tau <= 0) return normalize(current + diff);
    final k = 1 - math.exp(-dt / tau);
    return normalize(current + diff * k);
  }

  /// Угол в диапазоне (−π, π].
  static double normalize(double angle) {
    var a = angle % (2 * math.pi);
    if (a > math.pi) a -= 2 * math.pi;
    return a;
  }

  /// Вектор, заданный относительно экрана (джойстик, клавиатура), — в мировые координаты.
  static Vec2 screenToWorld(Vec2 v, double angle) => v.rotated(angle);

  /// Мировой вектор — в экранные оси (без масштаба).
  static Vec2 worldToScreen(Vec2 v, double angle) => v.rotated(-angle);
}
