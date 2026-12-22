import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';

// TASK-134: с мечами правый стик сдвигает обзор, а не управляет мечами.
void main() {
  test('с мечами правый стик сдвигает обзор, прицел на сервер не уходит', () {
    final c = GameControls(nowMs: () => 0)..swordsman = () => true;
    c.rightStick = const Vec2(0.6, -0.8);
    expect(c.viewShift, const Vec2(0.6, -0.8));
    expect(c.takeIntent().aim, Vec2.zero);
  });

  test('со стрельбой правый стик — прицел, обзор не сдвигается', () {
    final c = GameControls(nowMs: () => 0);
    c.rightStick = const Vec2(1, 0);
    expect(c.viewShift, Vec2.zero);
    expect(c.takeIntent().aim, const Vec2(1, 0));
  });

  test('мёртвая зона стика не сдвигает обзор', () {
    final c = GameControls(nowMs: () => 0)..swordsman = () => true;
    c.rightStick = const Vec2(0.1, 0);
    expect(c.viewShift, Vec2.zero);
  });
}
