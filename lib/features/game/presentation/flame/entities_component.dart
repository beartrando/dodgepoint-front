import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/domain/entities.dart';
import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

Offset _o(Vec2 v) => Offset(v.x, v.y);

/// Draws every dynamic object of the [GameSession] in world coordinates.
class EntitiesComponent extends Component {
  final GameSession session;
  double _time = 0;

  EntitiesComponent(this.session) : super(priority: 1);

  final _player = Paint()..color = GamePalette.player;
  final _heading = Paint()
    ..color = GamePalette.playerHeading
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  final _enemy = Paint()..color = GamePalette.enemy;
  final _playerShot = Paint()..color = GamePalette.playerShot;
  final _enemyShot = Paint()..color = GamePalette.enemyShot;
  final _pickup = Paint()..color = GamePalette.pickup;
  final _pickupCross = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  final _targetRing = Paint()
    ..color = GamePalette.target
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  final _aimLine = Paint()
    ..color = GamePalette.target.withValues(alpha: 0.6)
    ..strokeWidth = 2;
  final _aimDot = Paint()..color = GamePalette.target;

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final c = session.config;

    final pickup = session.pickup;
    if (pickup != null) {
      final p = _o(pickup.position);
      final pulse = 1 + 0.12 * math.sin(_time * 5);
      final r = c.pickupRadius * pulse;
      canvas.drawCircle(p, r, _pickup);
      final arm = r * 0.55;
      canvas.drawLine(p.translate(-arm, 0), p.translate(arm, 0), _pickupCross);
      canvas.drawLine(p.translate(0, -arm), p.translate(0, arm), _pickupCross);
    }

    for (final e in session.enemies) {
      canvas.drawCircle(_o(e.position), c.enemyRadius, _enemy);
    }

    final target = session.target;
    if (target != null) {
      final center = _o(target.position);
      final spin = _time * 2;
      final r = c.enemyRadius + 9;
      // Four rotating arcs around the selected enemy.
      for (var i = 0; i < 4; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: r),
          spin + i * math.pi / 2,
          math.pi / 4,
          false,
          _targetRing,
        );
      }
      if (session.aimX.abs() > 0.05) {
        final aim = _o(session.aimPointFor(target));
        canvas.drawLine(center, aim, _aimLine);
        canvas.drawCircle(aim, 5, _aimDot);
      }
    }

    for (final p in session.projectiles) {
      canvas.drawCircle(
        _o(p.position),
        c.projectileRadius,
        p.owner == ProjectileOwner.player ? _playerShot : _enemyShot,
      );
    }

    _renderPlayer(canvas);
  }

  void _renderPlayer(Canvas canvas) {
    // Blink while invulnerable.
    if (session.isInvulnerable && (_time * 12).floor().isEven) return;
    final c = session.config;
    final p = _o(session.player.position);
    canvas.drawCircle(p, c.playerRadius, _player);
    final h = session.player.heading;
    canvas.drawLine(p, p + Offset(h.x, h.y) * (c.playerRadius * 0.9), _heading);
  }
}
