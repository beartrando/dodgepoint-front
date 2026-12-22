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
