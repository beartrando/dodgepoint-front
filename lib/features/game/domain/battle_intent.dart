import 'package:front/features/game/domain/vec2.dart';

/// Управляющее намерение игрока на ближайший срок (сервер держит его 1 с).
/// Передаёт намерение, а не результат: результат рассчитывает сервер.
/// Цель сервер выбирает сам — ближайший противник (DODGEPOINT-37).
class BattleIntent {
  /// Направление движения (левый стик), длина ≤ 1.
  final Vec2 move;

  /// Правый стик стрелка (TASK-57): направление стрельбы в координатах арены,
  /// длина ≤ 1; ноль — автоприцел по ближайшей цели (выбирает сервер).
  /// Уходит в BattleIntent.fire_direction.
  final Vec2 aim;

  /// Тап по правому стику (DODGEPOINT-38): взять оружие из лутбокса, которого
  /// касается игрок. Уходит в одном пакете.
  final bool pick;

  /// Сдвиг обзора правым стиком с мечами (TASK-134, TASK-149): от игрока до центра экрана
  /// в координатах арены, ед. Сервер передаёт его зрителям. Уходит в BattleIntent.look.
  final Vec2 look;

  const BattleIntent({this.move = Vec2.zero, this.aim = Vec2.zero, this.pick = false, this.look = Vec2.zero});

  /// Нет ввода. Пустое намерение отправляется только как сигнал остановки (IntentSender).
  /// Сдвиг обзора меньше единицы — его нет.
  bool get isIdle => move.lengthSquared < 1e-6 && aim.lengthSquared < 1e-6 && !pick && look.lengthSquared < 1;
}
