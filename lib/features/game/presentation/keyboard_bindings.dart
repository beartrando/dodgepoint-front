import 'package:flutter/services.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Дискретные действия с клавиатуры на экране битвы.
enum GameKeyAction {
  /// Выстрел (в бою).
  fire,

  /// Следующая, более дальняя цель.
  nextTarget,

  /// Ближайшая цель.
  nearestTarget,

  /// Показать / скрыть рейтинг.
  toggleRating,
}

/// Раскладка клавиатуры для десктопа и веба.
///
/// | Клавиши            | Действие                                   |
/// |--------------------|--------------------------------------------|
/// | WASD               | движение (как левый джойстик)              |
/// | ← / →              | смещение выстрела (как ползунок)           |
/// | ↑                  | следующая (более дальняя) цель             |
/// | ↓                  | ближайшая цель                             |
/// | Shift, Space       | доп. выстрел                               |
/// | Tab                | рейтинг                                    |
class KeyboardBindings {
  KeyboardBindings._();

  static final Map<LogicalKeyboardKey, GameKeyAction> _actions = {
    LogicalKeyboardKey.shiftLeft: GameKeyAction.fire,
    LogicalKeyboardKey.shiftRight: GameKeyAction.fire,
    LogicalKeyboardKey.space: GameKeyAction.fire,
    LogicalKeyboardKey.arrowUp: GameKeyAction.nextTarget,
    LogicalKeyboardKey.arrowDown: GameKeyAction.nearestTarget,
    LogicalKeyboardKey.tab: GameKeyAction.toggleRating,
  };

  /// Направление движения по WASD, длина ≤ 1.
  static Vec2 move(Set<LogicalKeyboardKey> keys) => Vec2(
    _axis(keys, LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD),
    _axis(keys, LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyS),
  ).clampLength(1);

  /// Смещение выстрела: ← — влево (-1), → — вправо (1), обе или ни одной — 0.
  static double aim(Set<LogicalKeyboardKey> keys) =>
      _axis(keys, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);

  static double _axis(Set<LogicalKeyboardKey> keys, LogicalKeyboardKey neg, LogicalKeyboardKey pos) =>
      (keys.contains(pos) ? 1.0 : 0.0) - (keys.contains(neg) ? 1.0 : 0.0);

  /// Действие для нажатой клавиши или null.
  static GameKeyAction? action(LogicalKeyboardKey key) => _actions[key];
}
