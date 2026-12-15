/// Игра сборки (TASK-60): один код — два приложения. Spin Sword Arena собирается
/// с --dart-define=GAME=spinswordarena (свой package id, название, иконки — в Gradle).
/// Сервер один: игра уходит при входе в бой, в истории и статистике.
enum AppGame {
  dodgepoint('Dodgepoint', 'GAME_DODGEPOINT'),
  spinSword('Spin Sword Arena', 'GAME_SPIN_SWORD');

  final String title;

  /// Значение proto battle.Game для тела и query запросов gateway.
  final String wire;

  const AppGame(this.title, this.wire);

  static AppGame parse(String value) => value == 'spinswordarena' ? AppGame.spinSword : AppGame.dodgepoint;
}

/// Игра этой сборки.
const AppGame appGame = String.fromEnvironment('GAME') == 'spinswordarena' ? AppGame.spinSword : AppGame.dodgepoint;
