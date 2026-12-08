import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/ui/widgets/arena_canvas.dart';

/// Клавиатура на экране битвы (браузер, десктоп): холст арены не перехватывает
/// фокус и нажатия — они доходят до обработчика экрана.
void main() {
  testWidgets('нажатия доходят до экрана битвы мимо холста Flame', (tester) async {
    final keys = <LogicalKeyboardKey>[];
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) keys.add(event.logicalKey);
          return KeyEventResult.handled;
        },
        child: ArenaCanvas(game: FlameGame()),
      ),
    ));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);

    expect(keys, [LogicalKeyboardKey.keyW, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.space]);
  });
}
