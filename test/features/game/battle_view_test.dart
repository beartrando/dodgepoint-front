import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';

/// Отрисовка по шкале времени мира (DODGEPOINT-16).
void main() {
  const speed = 130.0; // ед/с вдоль X
  final t0 = DateTime.utc(2026, 1, 1);
  DateTime at(double seconds) => t0.add(Duration(microseconds: (seconds * 1e6).round()));

  /// Снимок шага [tick]: объект движется равномерно, мир на момент tick × 50 мс.
  BattleState snapshot(int tick, double receivedAt, {String id = 'b1', double? x, Vec2? velocity}) {
    final world = tick * 0.05;
    return BattleState(
      id: id,
      status: BattleStatus.started,
      mapWidth: 2000,
      mapHeight: 2000,
      participants: [
        BattleParticipant(
          profileId: 'p',
          state: ParticipantState.active,
          connected: true,
          position: Vec2(x ?? speed * world, 0),
          velocity: velocity ?? const Vec2(speed, 0),
          radius: 18,
          lives: 5,
          invulnerableUntil: null,
          targetId: null,
          aim: Vec2.zero,
        ),
      ],
      projectiles: const [],
      pickups: const [],
      receivedAt: at(receivedAt),
      tick: tick,
      worldTimeMs: (world * 1000).round(),
    );
  }

  late BattleView view;

  setUp(() => view = BattleView('me'));

  /// Позиция по шкале (без сглаживания поправки).
  double shownX(double now) {
    final p = view.value!.participants.single;
    return view.extrapolate(p.position, p.velocity, at(now)).x;
  }

  /// Позиция, как её видит игрок (со сглаживанием поправки).
  double smoothX(double now) {
    final p = view.value!.participants.single;
    return view.extrapolate(p.position, p.velocity, at(now), key: 'p').x;
  }

  /// Снимки 1..[upTo] приходят ровно, с задержкой сети [latency].
  void steady(int upTo, {double latency = 0.1}) {
    for (var tick = 1; tick <= upTo; tick++) {
      view.value = snapshot(tick, tick * 0.05 + latency);
    }
  }

  test('ровные снимки — объект движется равномерно, по времени мира', () {
    steady(10);

    // Последний снимок: мир 0.5 с, пришёл в 0.6 с. Часы: мир = локальное − 0.1.
    expect(shownX(0.6), closeTo(speed * 0.5, 1e-3));
    expect(shownX(0.625), closeTo(speed * 0.525, 1e-3));
  });

  test('снимок задержан — объект едет дальше, без замирания', () {
    steady(10);

    // Следующий снимок опаздывает на 150 мс: часы идут, объект едет.
    final before = shownX(0.64);
    final later = shownX(0.74);

    expect(later - before, closeTo(speed * 0.1, 1e-3));
  });

  test('пачка снимков после задержки — без скачка вперёд и отката назад', () {
    steady(10);
    final beforeBurst = smoothX(0.79);

    // Шаги 11, 12, 13 пришли разом в 0.8 с (должны были в 0.65, 0.7, 0.75).
    final shown = <double>[];
    for (final tick in [11, 12, 13]) {
      view.value = snapshot(tick, 0.8);
      shown.add(smoothX(0.8));
    }

    // Каждый снимок пачки встаёт на шкалу: показанное положение не скачет между ними.
    for (final x in shown) {
      expect(x - beforeBurst, inInclusiveRange(0, speed * 0.02));
    }

    // Дальше — равномерно вперёд, без отката.
    expect(smoothX(0.85) - smoothX(0.8), closeTo(speed * 0.05, 0.5));
  });

  test('вращение мечей: время по часам мира без остановок — снимок раньше часов и пауза до 1 с', () {
    steady(10);

    // Часы: мир = локальное − 0.1. Вращение равномерно в обе стороны от снимка, без «плато».
    final ages = [for (final t in [0.55, 0.57, 0.6, 0.7, 0.8, 1.0]) view.spinAge(at(t))];
    expect(ages, [for (final a in [-0.05, -0.03, 0.0, 0.1, 0.2, 0.4]) closeTo(a, 1e-6)]);
    expect(view.spinAge(at(10)), BattleView.maxSpinExtrapolation);
  });

  test('снимки перестали приходить — дорисовка ограничена', () {
    steady(10);

    expect(shownX(5), closeTo(speed * (0.5 + BattleView.maxExtrapolation), 1e-3));
  });

  test('пауза больше 0.5 с — часы сбрасываются на текущий снимок', () {
    steady(10);

    // Приложение свернули на 3 с: шаг 70 (мир 3.5 с) пришёл в 6.6 с.
    view.value = snapshot(70, 6.6);

    expect(shownX(6.6), closeTo(speed * 3.5, 1e-3));
  });

  test('смена битвы — часы сбрасываются', () {
    steady(10);

    view.value = snapshot(1, 20, id: 'b2');

    expect(shownX(20), closeTo(speed * 0.05, 1e-3));
  });

  test('снимок с tick == 0 часы не сбивает и показывается «сейчас»', () {
    steady(10);
    final zero = BattleState(
      id: 'b1',
      status: BattleStatus.started,
      mapWidth: 2000,
      mapHeight: 2000,
      participants: snapshot(10, 0.6).participants,
      projectiles: const [],
      pickups: const [],
      receivedAt: at(0.61),
    );

    view.value = zero;
    expect(shownX(0.61), closeTo(speed * 0.5, 1e-3));

    // Следующий обычный снимок встаёт на шкалу как прежде.
    view.value = snapshot(11, 0.65);
    expect(shownX(0.65), closeTo(speed * 0.55, 1e-3));
  });

  test('снимок со старым номером шага отбрасывается', () {
    steady(10);
    final current = view.value;

    view.value = snapshot(9, 0.7);

    expect(identical(view.value, current), isTrue);
  });

  test('engine перезапустился (номер шага сильно меньше) — снимок принят, часы сброшены', () {
    steady(300);

    view.value = snapshot(1, 20);

    expect(view.value!.tick, 1);
    expect(shownX(20), closeTo(speed * 0.05, 1e-3));
  });

  test('объект сменил скорость за время задержки — поправка гасится плавно, без прыжка', () {
    steady(10);
    final beforeX = smoothX(0.7); // экстраполяция по старой скорости

    // Снимок 12 (мир 0.6) пришёл в 0.7: объект на самом деле остановился в 0.55.
    view.value = snapshot(12, 0.7, x: speed * 0.55, velocity: Vec2.zero);

    final justAfter = smoothX(0.7);
    final settled = smoothX(1.5);

    expect(justAfter, closeTo(beforeX, 1e-3)); // в момент прихода — без прыжка
    expect(settled, closeTo(speed * 0.55, 0.01)); // через несколько кадров — точное положение
  });

  test('без ключа объекта — без сглаживания (позиция по шкале)', () {
    steady(10);
    final p = view.value!.participants.single;

    expect(view.extrapolate(p.position, p.velocity, at(0.6)).x, closeTo(speed * 0.5, 1e-3));
  });
}
