import 'package:flutter/services.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Дискретные действия с клавиатуры на экране битвы.
enum GameKeyAction {
  /// Показать / скрыть рейтинг.
  toggleRating,

  /// Взять оружие из лутбокса (как тап по правому джойстику, DODGEPOINT-38).
  pick,

  /// Апгрейд (как кнопка над правым джойстиком, TASK-179).
  upgrade,
}

/// Раскладка клавиатуры для десктопа и веба.
///
/// | Клавиши            | Действие                                                    |
/// |--------------------|-------------------------------------------------------------|
/// | WASD               | движение (как левый джойстик)                               |
/// | ← / →              | поворот выстрелов относительно цели (правый джойстик вбок), |
/// |                    | плавно: удержание — до ±45° за 0.6 с (GameControls)         |
/// | ↑ / ↓              | заряд способности вверх / вниз (правый джойстик), плавно    |
/// | Пробел             | взять оружие из лутбокса (тап по правому джойстику)         |
/// | E                  | апгрейд, когда есть кнопка (TASK-179)                       |
/// | Tab                | рейтинг                                                     |
class KeyboardBindings {
  KeyboardBindings._();

  static final Map<LogicalKeyboardKey, GameKeyAction> _actions = {
    LogicalKeyboardKey.tab: GameKeyAction.toggleRating,
    LogicalKeyboardKey.space: GameKeyAction.pick,
    LogicalKeyboardKey.keyE: GameKeyAction.upgrade,
  };

  /// Направление движения по WASD, длина ≤ 1.
  static Vec2 move(Set<LogicalKeyboardKey> keys) => Vec2(
    _axis(keys, LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD),
    _axis(keys, LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyS),
  ).clampLength(1);

  /// Правый стик по стрелкам, экранные оси (y вниз), длина ≤ 1.
  static Vec2 aim(Set<LogicalKeyboardKey> keys) => Vec2(
    _axis(keys, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight),
    _axis(keys, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown),
  ).clampLength(1);

  static double _axis(Set<LogicalKeyboardKey> keys, LogicalKeyboardKey neg, LogicalKeyboardKey pos) =>
      (keys.contains(pos) ? 1.0 : 0.0) - (keys.contains(neg) ? 1.0 : 0.0);

  /// Действие для нажатой клавиши или null.
  static GameKeyAction? action(LogicalKeyboardKey key) => _actions[key];
}
