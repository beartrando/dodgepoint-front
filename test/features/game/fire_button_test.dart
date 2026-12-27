import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/ui/widgets/fire_button.dart';

/// Кнопка выстрела (TASK-248).
void main() {
  late List<String> log;
  setUp(() => log = []);

  Widget app({bool shown = true}) => MaterialApp(
    home: Align(
      child: SizedBox(
        width: 300,
        height: 300,
        child: shown
            ? FireButton(
                onHeld: (held) => log.add(held ? 'зажата' : 'отпущена'),
                onTap: () => log.add('тап'),
                child: const SizedBox(),
              )
            : null,
      ),
    ),
  );

  testWidgets('нажатие — тап и удержание, отпускание — конец; касание в любом месте зоны', (tester) async {
    await tester.pumpWidget(app());

    final finger = await tester.startGesture(tester.getTopLeft(find.byType(FireButton)) + const Offset(5, 5));
    expect(log, ['зажата', 'тап']);
    await finger.moveBy(const Offset(-200, 0));
    expect(log, hasLength(2));
    await finger.up();
    expect(log.last, 'отпущена');
  });

  testWidgets('два пальца по очереди: каждый — тап, зажата до последнего', (tester) async {
    await tester.pumpWidget(app());
    final center = tester.getCenter(find.byType(FireButton));

    final first = await tester.startGesture(center, pointer: 1);
    final second = await tester.startGesture(center, pointer: 2);
    await first.up();
    expect(log, ['зажата', 'тап', 'тап']);
    await second.up();
    expect(log, ['зажата', 'тап', 'тап', 'отпущена']);
  });

  testWidgets('убрали с экрана под пальцем — отпущена', (tester) async {
    await tester.pumpWidget(app());
    final finger = await tester.startGesture(tester.getCenter(find.byType(FireButton)));
    await tester.pumpWidget(app(shown: false));
    expect(log.last, 'отпущена');
    await finger.up();
    expect(log, hasLength(3));
  });
}
