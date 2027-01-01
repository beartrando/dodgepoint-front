import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/infrastructure/latest_snapshot.dart';

/// За кадр — один снимок, последний (TASK-314).
void main() {
  late List<String> shown;
  late List<void Function()> frames;
  late LatestSnapshot latest;

  void frame() {
    final due = [...frames];
    frames.clear();
    for (final callback in due) {
      callback();
    }
  }

  void arrive(String battle, int tick) => latest.add(battle, () => shown.add('$battle$tick'));

  setUp(() {
    shown = [];
    frames = [];
    latest = LatestSnapshot(onNextFrame: frames.add);
  });

  test('по одному за кадр — каждый показан сразу', () {
    for (var i = 1; i <= 3; i++) {
      arrive('a', i);
      expect(shown.last, 'a$i');
      frame();
    }
    expect(shown, ['a1', 'a2', 'a3']);
  });

  test('пачка — первый сразу, дальше только последний', () {
    for (var i = 1; i <= 10; i++) {
      arrive('a', i);
    }
    expect(shown, ['a1']);
    frame();
    expect(shown, ['a1', 'a10']);
    frame();
    frame();
    arrive('a', 11);
    expect(shown, ['a1', 'a10', 'a11']);
  });

  test('последний снимок прежнего боя не теряется', () {
    for (var i = 1; i <= 3; i++) {
      arrive('a', i);
    }
    arrive('b', 1);
    frame();
    expect(shown, ['a1', 'a3', 'b1']);
  });
}
