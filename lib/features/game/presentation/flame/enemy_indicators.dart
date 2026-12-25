import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle, FontWeight, TextDirection, Shadow;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/flame/magnet_indicator.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Ближайшие противники за краем экрана (TASK-195), у края, как магнит (TASK-143): схема соперника —
/// его предмет и вокруг столько колец, сколько у него рядов, — стрелка в его сторону и расстояние.
/// Выбранная цель показана всегда, на любом расстоянии, со стрелкой своего цвета.
class EnemyIndicators extends Component {
  final BattleView view;
  final double Function() zoom;
  final double Function() angle;
  final Anchor Function() anchor;
  final Vec2 Function() shift;
  final Vector2 Function() viewportSize;

  /// Докуда от игрока видны указатели, ед, и сколько их не больше.
  static const double range = 1200;
  static const int limit = 5;

  /// Больше колец не рисуется: указатель занял бы пол-экрана.
  static const int maxRings = 8;

  static const double _core = 15;
  static const double _ringGap = 3;
  static const double _arrowSize = 10;

  EnemyIndicators({
    required this.view,
    required this.zoom,
    required this.angle,
    required this.anchor,
    required this.shift,
    required this.viewportSize,
  });

  final _back = Paint()..color = const Color(0xB3101820);
  final _ring = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  final _enemyArrow = Paint()..color = GamePalette.enemy;
  final _targetArrow = Paint()..color = GamePalette.target;
  final Map<SwordSkin, Picture> _items = {};
  final Map<int, TextPainter> _labels = {};

  /// Рядов, в которых есть мечи.
  static int rows(BattleParticipant p) => p.swords.where((row) => row.count > 0).length;

  static double _outer(BattleParticipant p) => _core + _ringGap * math.min(maxRings, rows(p));

  /// Кого показывать, от дальнего к ближнему: ближний рисуется поверх.
  static List<BattleParticipant> choose(BattleState state, BattleParticipant me, bool Function(BattleParticipant) hidden) {
    double distance(BattleParticipant p) => (p.position - me.position).length;
    final others = [
      for (final p in state.participants)
        if (p.isActive && p.profileId != me.profileId && hidden(p)) p,
    ]..sort((a, b) => distance(a).compareTo(distance(b)));
    final near = others.where((p) => distance(p) <= range).take(limit).toList();
    final target = others.where((p) => p.profileId == me.targetId).firstOrNull;
    if (target != null && !near.contains(target)) near.add(target);

    return near.reversed.toList();
  }

  @override
  void render(Canvas canvas) {
    final me = view.me;
    final state = view.value;
    if (me == null || state == null || !me.isActive) return;

    final now = DateTime.now();
    final size = viewportSize();
    final origin = Offset(size.x * anchor().x, size.y * anchor().y);
    final mine = view.extrapolate(me.position, me.velocity, now, key: me.profileId);
    Vec2 at(BattleParticipant p) => view.extrapolate(p.position, p.velocity, now, key: p.profileId);
    Offset direction(BattleParticipant p) {
      final rel = CameraRotation.worldToScreen(at(p) - mine - shift(), angle());
      return Offset(rel.x, rel.y) * zoom();
    }

    bool hidden(BattleParticipant p) {
      final screen = origin + direction(p);
      final r = p.radius * zoom();
      return screen.dx < -r || screen.dy < -r || screen.dx > size.x + r || screen.dy > size.y + r;
    }

    for (final p in choose(state, me, hidden)) {
      final dir = direction(p);
      final outer = _outer(p);
      final pos = MagnetIndicator.edgePoint(origin, dir, Size(size.x, size.y), outer + _arrowSize + 5);
      if (pos == null) continue;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      _paintEnemy(canvas, p, outer);
      canvas.save();
      canvas.rotate(math.atan2(dir.dy, dir.dx));
      canvas.translate(outer + 3, 0);
      canvas.drawPath(_arrow, p.profileId == me.targetId ? _targetArrow : _enemyArrow);
      canvas.restore();

      final label = _label((at(p) - mine).length);
      // Под указателем; стрелка смотрит вниз — над ним, чтобы её не закрыть.
      final below = dir.dy < dir.distance * 0.5;
      label.paint(canvas, Offset(-label.width / 2, below ? outer + 2 : -outer - 2 - label.height));
      canvas.restore();
    }
  }

  static final _arrow = Path()
    ..moveTo(_arrowSize, 0)
    ..lineTo(0, -_arrowSize * 0.7)
    ..lineTo(0, _arrowSize * 0.7)
    ..close();

  void _paintEnemy(Canvas canvas, BattleParticipant p, double outer) {
    canvas.drawCircle(Offset.zero, outer + 1, _back);

    if (!p.isSwordsman) {
      WeaponVisuals.paintGlyph(canvas, Offset.zero, _core * 1.4, p.primary?.pattern ?? WeaponPattern.single, GamePalette.enemy);
      return;
    }

    _ring.color = SwordShape.accent(p.skin);
    for (var i = 1; i <= math.min(maxRings, rows(p)); i++) {
      canvas.drawCircle(Offset.zero, _core + _ringGap * i - _ringGap / 2, _ring);
    }
    canvas.drawPicture(_items.putIfAbsent(p.skin, () => _item(p.skin)));
  }

  /// Предмет стоймя посередине, по высоте — внутри первого кольца.
  static Picture _item(SwordSkin skin) {
    const shape = SwordShape(13, 10);
    final height = skin == SwordSkin.blade ? shape.length : shape.length / 2 * 1.25;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(_core * 1.8 / height)
      ..rotate(-math.pi / 2)
      ..translate(-(shape.start + shape.tip) / 2, 0);
    shape.paint(canvas, skin, wounded: false);

    return recorder.endRecording();
  }

  /// Расстояние до десятков: подпись не мельтешит и берётся готовой.
  TextPainter _label(double distance) => _labels.putIfAbsent(
    (distance / 10).round() * 10,
    () => TextPainter(
      text: TextSpan(
        text: '${(distance / 10).round() * 10}',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Color(0xFF000000), blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(),
  );

  @override
  void onRemove() {
    for (final picture in _items.values) {
      picture.dispose();
    }
    for (final label in _labels.values) {
      label.dispose();
    }
    _items.clear();
    _labels.clear();
    super.onRemove();
  }
}
