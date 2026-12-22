import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle, FontWeight, TextDirection, Shadow;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

/// Ближайший магнит (TASK-143): у края экрана — значок магнита, стрелка в его сторону
/// и расстояние до него, пока магнит вне видимой области.
class MagnetIndicator extends Component {
  final BattleView view;
  final double Function() zoom;
  final double Function() angle;
  final Anchor Function() anchor;
  final Vec2 Function() shift;
  final Vector2 Function() viewportSize;

  static const double _edgeInset = 34;
  static const double _arrowSize = 10;
  static const double _icon = 22;

  MagnetIndicator({
    required this.view,
    required this.zoom,
    required this.angle,
    required this.anchor,
    required this.shift,
    required this.viewportSize,
  });

  final _arrow = Paint()..color = BonusVisuals.bonus(BonusKind.magnet);
  final _back = Paint()..color = const Color(0xB3101820);
  TextPainter? _label;
  int _labelDistance = -1;

  /// Ближайший к [from] магнит на поле или null.
  static BattlePickup? nearest(Iterable<BattlePickup> pickups, Vec2 from) {
    BattlePickup? best;
    var bestD = double.infinity;
    for (final p in pickups) {
      if (p.bonus != BonusKind.magnet) continue;
      final d = (p.position - from).length;
      if (d < bestD) {
        bestD = d;
        best = p;
      }
    }
    return best;
  }

  /// Куда у рамки (отступ [inset]) приходится луч от [origin] по [dir]; null — нет направления.
  static Offset? edgePoint(Offset origin, Offset dir, Size size, double inset) {
    if (dir.distanceSquared < 1e-9) return null;
    double limit(double from, double d, double max) {
      if (d.abs() < 1e-6) return double.infinity;
      final edge = d > 0 ? max - inset : inset;
      return math.max(0, (edge - from) / d);
    }

    final scale = math.min(limit(origin.dx, dir.dx, size.width), limit(origin.dy, dir.dy, size.height));
    return origin + dir * scale;
  }

  @override
  void render(Canvas canvas) {
    final me = view.me;
    final state = view.value;
    if (me == null || state == null || !me.isActive) return;

    final now = DateTime.now();
    final mine = view.extrapolate(me.position, me.velocity, now, key: me.profileId);
    final magnet = nearest(state.pickups, mine);
    if (magnet == null) return;

    final size = viewportSize();
    final origin = Offset(size.x * anchor().x, size.y * anchor().y);
    final rel = CameraRotation.worldToScreen(magnet.position - mine - shift(), angle());
    final dir = Offset(rel.x, rel.y) * zoom();
    final screen = origin + dir;
    final r = magnet.radius * zoom();
    final visible = screen.dx >= -r && screen.dy >= -r && screen.dx <= size.x + r && screen.dy <= size.y + r;
    if (visible) return;

    final pos = edgePoint(origin, dir, Size(size.x, size.y), _edgeInset);
    if (pos == null) return;
    final heading = math.atan2(dir.dy, dir.dx);

    // Стрелка — снаружи значка, в сторону магнита.
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.drawCircle(Offset.zero, _icon * 0.75, _back);
    BonusVisuals.paintMagnet(canvas, Rect.fromCenter(center: Offset.zero, width: _icon, height: _icon), _arrow.color);
    canvas.save();
    canvas.rotate(heading);
    canvas.translate(_icon * 0.75 + 3, 0);
    canvas.drawPath(
      Path()
        ..moveTo(_arrowSize, 0)
        ..lineTo(0, -_arrowSize * 0.7)
        ..lineTo(0, _arrowSize * 0.7)
        ..close(),
      _arrow,
    );
    canvas.restore();

    // Расстояние — под значком (у нижнего края — над ним), в единицах мира.
    final label = _text((magnet.position - mine).length.round());
    final below = pos.dy + _icon + label.height < size.y;
    final y = below ? _icon * 0.75 + 2 : -_icon * 0.75 - 2 - label.height;
    label.paint(canvas, Offset(-label.width / 2, y));
    canvas.restore();
  }

  TextPainter _text(int distance) {
    if (_label != null && _labelDistance == distance) return _label!;
    _label?.dispose();
    _labelDistance = distance;
    return _label = TextPainter(
      text: TextSpan(
        text: '$distance',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Color(0xFF000000), blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void onRemove() {
    _label?.dispose();
    super.onRemove();
  }
}
