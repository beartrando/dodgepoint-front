import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Стрелка у края экрана в сторону выбранной цели, когда она вне видимой области.
/// Учитывает поворот камеры и то, что игрок стоит не в центре экрана.
class OffscreenTargetIndicator extends Component {
  final BattleView view;
  final double Function() zoom;
  final double Function() angle;
  final Anchor Function() anchor;

  /// Сдвиг обзора от игрока, ед (TASK-134): центр экрана — игрок плюс сдвиг.
  final Vec2 Function() shift;
  final Vector2 Function() viewportSize;

  static const double _edgeInset = 28;
  static const double _arrowSize = 14;

  OffscreenTargetIndicator({
    required this.view,
    required this.zoom,
    required this.angle,
    required this.anchor,
    this.shift = _noShift,
    required this.viewportSize,
  });

  static Vec2 _noShift() => Vec2.zero;

  final _paint = Paint()..color = GamePalette.target;

  @override
  void render(Canvas canvas) {
    final target = view.target;
    final me = view.me;
    if (target == null || me == null || !target.isActive) return;

    final now = DateTime.now();
    final size = viewportSize();
    final origin = Offset(size.x * anchor().x, size.y * anchor().y);
    final rel = CameraRotation.worldToScreen(
      view.extrapolate(target.position, target.velocity, now, key: target.profileId) -
          view.extrapolate(me.position, me.velocity, now, key: me.profileId) -
          shift(),
      angle(),
    );
    final dir = Offset(rel.x, rel.y) * zoom();
    final screen = origin + dir;
    final r = target.radius * zoom();

    final visible = screen.dx >= -r && screen.dy >= -r && screen.dx <= size.x + r && screen.dy <= size.y + r;
    if (visible || dir.distanceSquared < 1e-9) return;

    // Луч от игрока до пересечения с рамкой, отступающей от краёв на _edgeInset.
    double limit(double from, double d, double max) {
      if (d.abs() < 1e-6) return double.infinity;
      final edge = d > 0 ? max - _edgeInset : _edgeInset;
      return math.max(0, (edge - from) / d);
    }

    final scale = math.min(limit(origin.dx, dir.dx, size.x), limit(origin.dy, dir.dy, size.y));
    final pos = origin + dir * scale;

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
