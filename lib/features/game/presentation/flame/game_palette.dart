import 'dart:ui';

abstract final class GamePalette {
  static const background = Color(0xFF05080D);
  static const floor = Color(0xFF101E2D);

  /// Отрезанная сужением часть арены — за стеной.
  static const outside = Color(0xFF0A1219);
  static const grid = Color(0xFF1A2E44);

  /// Колонна в центре арены (TASK-98).
  static const column = Color(0xFF24506E);
  static const wall = Color(0xFF4FC3F7);
  static const player = Color(0xFF4CAF50);
  static const playerHeading = Color(0xFFC8E6C9);
  static const enemy = Color(0xFFE53935);
  static const target = Color(0xFFFFD54F);
  static const playerShot = Color(0xFFFFEB3B);
  static const enemyShot = Color(0xFFFF7043);
  static const pickup = Color(0xFFEC407A);
}
