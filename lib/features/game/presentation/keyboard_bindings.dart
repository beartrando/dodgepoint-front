import 'package:flutter/services.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Дискретные действия с клавиатуры на экране битвы.
enum GameKeyAction {
  /// Показать / скрыть рейтинг.
  toggleRating,

  /// Выстрел (TASK-248).
  fire,

  /// Апгрейд (как кнопка над правым джойстиком, TASK-179).
  upgrade,
}

/// Раскладка клавиатуры для десктопа и веба.
///
/// | Клавиши            | Действие                                                    |
/// |--------------------|-------------------------------------------------------------|
/// | WASD               | движение (как левый джойстик)                               |
/// | Стрелки            | с мечами — сдвиг обзора (правый джойстик), плавно           |
/// | Пробел             | стрелку — кнопка выстрела (TASK-248)                        |
/// | E                  | апгрейд, когда есть кнопка (TASK-179)                       |
/// | Tab                | рейтинг                                                     |
class KeyboardBindings {
  KeyboardBindings._();

  static final Map<LogicalKeyboardKey, GameKeyAction> _actions = {
    LogicalKeyboardKey.tab: GameKeyAction.toggleRating,
    LogicalKeyboardKey.space: GameKeyAction.fire,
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

  /// Зажата кнопка выстрела.
  static bool fire(Set<LogicalKeyboardKey> keys) =>
      keys.contains(LogicalKeyboardKey.space);

  /// Действие для нажатой клавиши или null.
  static GameKeyAction? action(LogicalKeyboardKey key) => _actions[key];
}
