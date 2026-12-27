import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/presentation/intent_sender.dart';

/// Сигнал остановки и его повтор до подтверждения (DODGEPOINT-17).
void main() {
  late GameControls controls;
  late List<BattleIntent> sent;
  late int ack;
  late bool allowed;
  late IntentSender sender;

  setUp(() {
    controls = GameControls();
    sent = [];
    ack = 0;
    allowed = true;
    sender = IntentSender(
      controls: controls,
      canSend: () => allowed,
      send: (intent) {
        sent.add(intent);
        return sent.length; // номер пакета = порядковый номер отправки
      },
      acknowledgedSeq: () => ack,
    );
  });

  void hold() => controls.leftStick = const Vec2(1, 0);
  void release() => controls.leftStick = Vec2.zero;
  int stops() => sent.where((i) => i.isIdle).length;

  test('TASK-248: вошёл в бой — пустое намерение до подтверждения, дальше без ввода ничего; вернулся в бой — снова', () {
    allowed = false;
    sender.flush();
    expect(sent, isEmpty);

    allowed = true;
    sender.flush();
    sender.flush();
    expect([sent.length, stops()], [2, 2]);

    ack = 2;
    sender.flush();
    sender.flush();
    expect(sent, hasLength(2));

    allowed = false;
    sender.flush();
    allowed = true;
    sender.flush();
    expect(sent, hasLength(3));
  });

  test('пока джойстик зажат — поток намерений с движением', () {
    hold();
    sender.flush();
    sender.flush();

    expect(sent, hasLength(2));
    expect(sent.every((i) => !i.isIdle), isTrue);
  });

  test('отпустил джойстик — пустые намерения на каждом шаге, пока нет подтверждения', () {
    hold();
    sender.flush(); // #1 движение
    release();
    sender.flush(); // #2 стоп
    sender.flush(); // #3 стоп
    sender.flush(); // #4 стоп

    expect(stops(), 3);
    expect(sender.isStopping, isTrue);
  });

  test('снимок с last_intent_seq ≥ номера сигнала — повтор прекращён', () {
    hold();
    sender.flush(); // #1
    release();
    sender.flush(); // #2 стоп
    sender.flush(); // #3 стоп

    ack = 2;
    sender.flush();
    sender.flush();

    expect(stops(), 2);
    expect(sender.isStopping, isFalse);
  });

  test('снимок с меньшим номером (подтверждено только движение) — повтор продолжается', () {
    hold();
    sender.flush(); // #1
    release();
    sender.flush(); // #2 стоп

    ack = 1;
    sender.flush(); // #3 стоп

    expect(stops(), 2);
    expect(sender.isStopping, isTrue);
  });

  test('подтверждения нет — повтор прекращается по пределу', () {
    hold();
    sender.flush();
    release();

    for (var i = 0; i < IntentSender.maxStopRepeats + 5; i++) {
      sender.flush();
    }

    expect(stops(), IntentSender.maxStopRepeats);
    expect(sender.isStopping, isFalse);
  });

  test('снова ввод во время повтора — повтор прекращён, обычный поток', () {
    hold();
    sender.flush();
    release();
    sender.flush(); // стоп
    hold();
    sender.flush();
    sender.flush();

    expect(stops(), 1);
    expect(sent.last.isIdle, isFalse);
    expect(sender.isStopping, isFalse);
  });

  test('управление пропало во время ввода — один сигнал остановки', () {
    hold();
    sender.flush();

    allowed = false;
    sender.flush();
    sender.flush();

    expect(stops(), 1);
  });

  test('сигнал не ушёл (нет соединения, номер 0) — подтверждение не засчитывается раньше времени', () {
    final noConnection = IntentSender(
      controls: controls,
      canSend: () => true,
      send: (intent) {
        sent.add(intent);
        return 0;
      },
      acknowledgedSeq: () => 100,
    );

    hold();
    noConnection.flush();
    release();
    noConnection.flush();
    noConnection.flush();

    expect(stops(), 2);
    expect(noConnection.isStopping, isTrue);
  });

  test('stopNow (пауза приложения) сбрасывает ввод и начинает сигнал остановки', () {
    hold();
    sender.flush();

    sender.stopNow();

    expect(sent.last.isIdle, isTrue);
    expect(sender.isStopping, isTrue);
  });

  test('кнопка выстрела без движения — тоже ввод: намерения идут, отпускание — сигнал остановки', () {
    controls.fireHeld = true;
    sender.flush();

    expect(sent.single.fireHeld, isTrue);

    controls.fireHeld = false;
    sender.flush();

    expect(sent.last.isIdle, isTrue);
  });

  test('DODGEPOINT-38: тап «взять» уходит сразу и один раз', () {
    controls.requestPick();

    expect(sent, hasLength(1));
    expect(sent.single.pick, isTrue);

    hold();
    sender.flush();

    expect(sent.last.pick, isFalse);
  });
}
