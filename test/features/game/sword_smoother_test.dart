import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/presentation/sword_rows_layout.dart';

void main() {
  group('SwordAngleSmoother (TASK-167)', () {
    final t0 = DateTime(2026);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('скачок углов у стены — меч доезжает плавно за ~0.15 с', () {
      final s = SwordAngleSmoother();

      s.apply('a:0', [0.0, 1.0], 0, at(0));
      // Дуги сменились: второй меч должен оказаться на 2.0.
      final first = s.apply('a:0', [0.0, 2.0], 0, at(16));
      expect(first[1], closeTo(1.0, 0.15));

      var last = first;
      for (var ms = 32; ms <= 1000; ms += 16) {
        last = s.apply('a:0', [0.0, 2.0], 0, at(ms));
      }
      expect(last[1], closeTo(2.0, 1e-3));
    });

    test('меч сломался, номера в списке сдвинулись — остальные не прыгают и не быстрее ряда (TASK-241)', () {
      for (final spin in [1.57, -3.14, 6.28]) {
        final s = SwordAngleSmoother();
        final n = spin.abs() > 6 ? 24 : 12;
        var angles = [for (var i = 0; i < n; i++) i * 2 * math.pi / n];
        List<double>? last;
        var ms = 0;

        // Снимок каждые 50 мс, кадр каждые 10 мс.
        for (var snapshot = 0; snapshot < 40; snapshot++) {
          // Сломался второй, раненый ушёл в начало списка.
          if (snapshot % 5 == 4 && angles.length > 3) {
            angles.removeAt(1);
            angles = [angles.last, ...angles.take(angles.length - 1)];
            last = null;
          }
          final speeds = List.filled(angles.length, spin);
          for (var frame = 0; frame < 5; frame++, ms += 10) {
            final now = s.apply('a:0', [for (final a in angles) a + spin * frame * 0.01], spin, at(ms), velocities: speeds);
            for (var i = 0; last != null && i < now.length; i++) {
              expect((now[i] - last[i]).abs(), lessThanOrEqualTo(spin.abs() * 0.01 * 1.2 + 1e-6));
            }
            // Нарисован там, где сервер, а не по пути к месту соседа.
            for (var i = 0; i < now.length; i++) {
              expect(now[i], closeTo(angles[i] + spin * frame * 0.01, 0.02));
            }
            last = now;
          }
          angles = [for (final a in angles) a + spin * 0.05];
        }
      }
    });

    test('обычное вращение не сглаживается — не отстаёт', () {
      final s = SwordAngleSmoother();
      const spin = 3.0;

      for (var ms = 0; ms <= 500; ms += 16) {
        final a = spin * ms / 1000;
        expect(s.apply('a:0', [a], spin, at(ms))[0], closeTo(a, 1e-9));
      }
    });

    test('без стены и без сдвига — ряд не отслеживается', () {
      final s = SwordAngleSmoother();

      s.apply('a:0', [0.0], 0, at(0), uniform: true);
      expect(s.has('a:0'), isFalse);

      s.apply('a:0', [0.0], 0, at(0));
      s.apply('a:0', [1.0], 0, at(16), uniform: true);
      expect(s.has('a:0'), isTrue);
      for (var ms = 32; ms <= 1000; ms += 16) {
        s.apply('a:0', [1.0], 0, at(ms), uniform: true);
      }
      expect(s.has('a:0'), isFalse);
    });
  });
}
