import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Стрелка у края экрана в сторону выбранной цели, когда она вне видимой области.
class OffscreenTargetIndicator extends Component {
  final BattleView view;
  final double Function() zoom;
  final Vector2 Function() viewportSize;

  static const double _edgeInset = 28;
  static const double _arrowSize = 14;

  OffscreenTargetIndicator({
    required this.view,
    required this.zoom,
    required this.viewportSize,
  });

  final _paint = Paint()..color = GamePalette.target;

  @override
  void render(Canvas canvas) {
    final target = view.target;
    final me = view.me;
    if (target == null || me == null || !target.isActive) return;

    final size = viewportSize();
    final half = Offset(size.x / 2, size.y / 2);
    final rel = target.position - me.position;
    final screen = half + Offset(rel.x, rel.y) * zoom();
    final r = target.radius * zoom();

    final visible = screen.dx >= -r && screen.dy >= -r && screen.dx <= size.x + r && screen.dy <= size.y + r;
    if (visible) return;

    final dir = screen - half;
    final hx = half.dx - _edgeInset;
    final hy = half.dy - _edgeInset;
    final scale = math.min(
      dir.dx.abs() < 1e-6 ? double.infinity : hx / dir.dx.abs(),
      dir.dy.abs() < 1e-6 ? double.infinity : hy / dir.dy.abs(),
    );
    final pos = half + dir * scale;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(math.atan2(dir.dy, dir.dx));
    final path = Path()
      ..moveTo(_arrowSize, 0)
      ..lineTo(-_arrowSize * 0.7, -_arrowSize * 0.7)
      ..lineTo(-_arrowSize * 0.3, 0)
      ..lineTo(-_arrowSize * 0.7, _arrowSize * 0.7)
      ..close();
    canvas.drawPath(path, _paint);
    canvas.restore();
  }
}
