/// Игра сборки (TASK-60): один код — три приложения. Spin Sword Arena собирается
/// с --dart-define=GAME=spinswordarena, Shadow Commandos Zone (TASK-262) — с GAME=shadowcommandoszone
/// (свой package id, название, иконки — в Gradle).
/// Сервер один: игра уходит при входе в бой, в истории и статистике.
enum AppGame {
  dodgepoint('Dodgepoint', 'GAME_DODGEPOINT'),
  spinSword('Spin Sword Arena', 'GAME_SPIN_SWORD'),
  shadowCommandos('Shadow Commandos Zone', 'GAME_SHADOW_COMMANDOS');

  final String title;

  /// Значение proto battle.Game для тела и query запросов gateway.
  final String wire;

  const AppGame(this.title, this.wire);

  static AppGame parse(String value) => switch (value) {
    'spinswordarena' => AppGame.spinSword,
    'shadowcommandoszone' => AppGame.shadowCommandos,
    _ => AppGame.dodgepoint,
  };
}

/// Игра этой сборки.
const AppGame appGame = _game == 'spinswordarena'
    ? AppGame.spinSword
    : _game == 'shadowcommandoszone'
    ? AppGame.shadowCommandos
    : AppGame.dodgepoint;

const String _game = String.fromEnvironment('GAME');
