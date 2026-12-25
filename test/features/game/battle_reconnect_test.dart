import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/battle_reconnect.dart';

/// Обрыв связи в бою (TASK-196).
void main() {
  late bool up;
  late bool inBattle;
  late int connects, resumes, failures;

  BattleReconnect create() {
    up = false;
    inBattle = true;
    connects = resumes = failures = 0;
    return BattleReconnect(
      connect: () async {
        connects++;
        if (!up) throw Exception('нет сервера');
      },
      resume: () => resumes++,
      awaitsSnapshot: () => inBattle,
      onFailed: () => failures++,
    );
  }

  test('пробует раз в секунду, входит в бой, пока не придёт снимок', () => fakeAsync((async) {
    final reconnect = create()..lost();
    async.elapse(const Duration(seconds: 3));
    expect([reconnect.active.value, connects, resumes], [true, 4, 0]);

    // Снимок прежнего соединения связь не восстанавливает.
    reconnect.snapshot();
    expect(reconnect.active.value, isTrue);

    up = true;
    async.elapse(const Duration(seconds: 2));
    expect([connects, resumes], [5, 2]);

    reconnect.snapshot();
    async.elapse(const Duration(minutes: 1));
    expect([reconnect.active.value, connects, resumes, failures], [false, 5, 2, 0]);
  }));

  test('связь снова оборвалась, пока ждали снимок, — подключается заново', () => fakeAsync((async) {
    final reconnect = create();
    up = true;
    reconnect.lost();
    async.elapse(const Duration(milliseconds: 100));
    reconnect.lost();
    async.elapse(const Duration(seconds: 1));
    expect([connects, resumes], [2, 2]);
    reconnect.dispose();
  }));

  test('30 секунд впустую — отказ, один раз', () => fakeAsync((async) {
    final reconnect = create()..lost();
    async.elapse(const Duration(seconds: 29));
    expect(failures, 0);
    async.elapse(const Duration(minutes: 1));
    expect([reconnect.active.value, failures], [false, 1]);
  }));

  test('боя ещё нет — хватает соединения', () => fakeAsync((async) {
    final reconnect = create();
    up = true;
    inBattle = false;
    reconnect.lost();
    async.elapse(const Duration(seconds: 5));
    expect([reconnect.active.value, connects, resumes], [false, 1, 1]);
  }));
}
