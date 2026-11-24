import 'package:front/features/game/domain/vec2.dart';

/// Смена цели в намерении.
enum TargetSwitch { none, next, prev }

/// Управляющее намерение игрока на ближайший срок (сервер держит его 100 мс).
/// Передаёт намерение, а не результат: результат рассчитывает сервер.
class BattleIntent {
  /// Направление движения, длина ≤ 1.
  final Vec2 move;

  /// Боковое смещение выстрела, -1..1.
  final double aimX;

  final TargetSwitch switchTarget;

  /// Дополнительный выстрел.
  final bool fire;

  const BattleIntent({
    this.move = Vec2.zero,
    this.aimX = 0,
    this.switchTarget = TargetSwitch.none,
    this.fire = false,
  });

  /// Без сигнала нет воздействия: пустое намерение не отправляется.
  bool get isIdle =>
      move.lengthSquared < 1e-6 &&
      aimX.abs() < 1e-3 &&
      switchTarget == TargetSwitch.none &&
      !fire;
}
