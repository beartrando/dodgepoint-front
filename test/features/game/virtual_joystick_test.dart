import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';

/// Выбывание с пальцем на стике (TASK-88): джойстик удалён, палец ещё на экране.
void main() {
  Widget screen({required bool playing, required GameControls controls, List<int>? picks}) => MaterialApp(
        home: playing
            ? Row(
                children: [
                  Expanded(
                    child: VirtualJoystick(
                      key: const ValueKey('left'),
                      onChanged: (o) => controls.leftStick = Vec2(o.dx, o.dy),
                    ),
                  ),
                  Expanded(
                    child: VirtualJoystick(
                      key: const ValueKey('right'),
                      onChanged: (o) => controls.rightStick = Vec2(o.dx, o.dy),
                      onTap: () => picks?.add(1),
                    ),
                  ),
                ],
              )
            : const SizedBox.expand(),
      );

  for (final side in ['left', 'right']) {
    testWidgets('$side: стик удалён при зажатом пальце — move и up без ошибок, направление сброшено', (tester) async {
      // Мечник: правый стик сдвигает обзор.
      final controls = GameControls()..swordsman = () => true;
      bool idle() => controls.takeIntent().isIdle && controls.viewShift == Vec2.zero;
      final picks = <int>[];

      await tester.pumpWidget(screen(playing: true, controls: controls, picks: picks));
      final finger = await tester.startGesture(tester.getCenter(find.byKey(ValueKey(side))));
      await finger.moveBy(const Offset(40, 0));
      expect(idle(), isFalse);

      await tester.pumpWidget(screen(playing: false, controls: controls, picks: picks));
      expect(idle(), isTrue);

      await finger.moveBy(const Offset(0, 30));
      expect(idle(), isTrue);
      await finger.up();
      expect(idle(), isTrue);
      expect(tester.takeException(), isNull);
      expect(picks, isEmpty);
    });
  }

  testWidgets('стик удалён, затем cancel — без ошибок', (tester) async {
    final controls = GameControls();

    await tester.pumpWidget(screen(playing: true, controls: controls));
    final finger = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('left'))));
    await tester.pumpWidget(screen(playing: false, controls: controls));
    await finger.cancel();

    expect(tester.takeException(), isNull);
  });

  testWidgets('возвращение в бой: старый палец не управляет, новое касание работает', (tester) async {
    final controls = GameControls();

    await tester.pumpWidget(screen(playing: true, controls: controls));
    final old = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('left'))), pointer: 1);
    await old.moveBy(const Offset(40, 0));
    await tester.pumpWidget(screen(playing: false, controls: controls));
    await tester.pumpWidget(screen(playing: true, controls: controls));

    await old.moveBy(const Offset(10, 0));
    expect(controls.takeIntent().isIdle, isTrue);

    final fresh = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('left'))), pointer: 2);
    await fresh.moveBy(const Offset(0, -56));
    expect(controls.takeIntent().move.y, closeTo(-1, 0.01));

    await old.up();
    expect(controls.takeIntent().move.y, closeTo(-1, 0.01));
    await fresh.up();
    expect(controls.takeIntent().isIdle, isTrue);
    expect(tester.takeException(), isNull);
  });
}
