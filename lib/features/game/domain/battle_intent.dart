import 'package:front/features/game/domain/vec2.dart';

/// Управляющее намерение игрока на ближайший срок (сервер держит его 1 с).
/// Передаёт намерение, а не результат: результат рассчитывает сервер.
/// Цель сервер выбирает сам — ближайший противник (DODGEPOINT-37).
class BattleIntent {
  /// Направление движения (левый стик), длина ≤ 1.
  final Vec2 move;

  /// Кнопка выстрела зажата (TASK-248): сервер стреляет по ближайшему противнику в радиусе поражения.
  final bool fireHeld;

  /// Кнопка выстрела нажата: следующий выстрел готов чуть раньше. Уходит в одном пакете.
  final bool fireTap;

  /// Тап по правому стику (DODGEPOINT-38): взять оружие из лутбокса, которого
  /// касается игрок. Уходит в одном пакете.
  final bool pick;

  /// Нажата кнопка апгрейда (TASK-179). Уходит в одном пакете.
  final bool upgrade;

  const BattleIntent({
    this.move = Vec2.zero,
    this.fireHeld = false,
    this.fireTap = false,
    this.pick = false,
    this.upgrade = false,
  });

  /// Нет ввода. Пустое намерение отправляется только как сигнал остановки (IntentSender).
  bool get isIdle =>
      move.lengthSquared < 1e-6 && !fireHeld && !fireTap && !pick && !upgrade;
}
