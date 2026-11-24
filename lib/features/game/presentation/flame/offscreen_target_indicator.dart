import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Screen-space arrow at the viewport edge pointing to the selected target
/// when it is outside the visible area. Added to the camera viewport.
class OffscreenTargetIndicator extends Component {
  final GameSession session;
  final double Function() zoom;
  final Vector2 Function() viewportSize;

  static const double _edgeInset = 28;
  static const double _arrowSize = 14;

  OffscreenTargetIndicator({
    required this.session,
    required this.zoom,
    required this.viewportSize,
  });

  final _paint = Paint()..color = GamePalette.target;

  @override
  void render(Canvas canvas) {
    final target = session.target;
    if (target == null) return;

    final size = viewportSize();
    final half = Offset(size.x / 2, size.y / 2);
    final rel = target.position - session.player.position;
    final screen = half + Offset(rel.x, rel.y) * zoom();
    final r = session.config.enemyRadius * zoom();

    final visible =
        screen.dx >= -r &&
        screen.dy >= -r &&
        screen.dx <= size.x + r &&
        screen.dy <= size.y + r;
    if (visible) return;

    // Intersect the ray from screen center with the inset rectangle.
    final dir = screen - half;
    final hx = half.dx - _edgeInset;
    final hy = half.dy - _edgeInset;
    final scale = math.min(
      dir.dx.abs() < 1e-6 ? double.infinity : hx / dir.dx.abs(),
      dir.dy.abs() < 1e-6 ? double.infinity : hy / dir.dy.abs(),
    );
    final pos = half + dir * scale;
    final angle = math.atan2(dir.dy, dir.dx);

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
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
