import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';

/// Холст арены (Flame). Фокус клавиатуры не берёт: GameWidget по умолчанию
/// забирает фокус и, если игра не обрабатывает клавиши сама, помечает каждое
/// нажатие обработанным — до экрана битвы (WASD, стрелки, пробел, Tab) они не
/// доходили, в браузере управление с клавиатуры не работало.
class ArenaCanvas extends StatelessWidget {
  final FlameGame game;

  const ArenaCanvas({super.key, required this.game});

  @override
  Widget build(BuildContext context) => ExcludeFocus(child: GameWidget(game: game, autofocus: false));
}
