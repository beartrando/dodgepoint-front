import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/sight_cone.dart';

/// Пол, сетка и стена круглой арены в мировых координатах. Арена — круг,
/// вписанный в mapWidth × mapHeight из снимка (так её считает сервер); стена — на радиусе
/// из снимка (арена не сужается, TASK-148). В центре может стоять колонна, а могут — колонны вразброс (TASK-150).
class ArenaComponent extends Component {
  final BattleView view;
  final double gridStep;

  /// Угол камеры: прочность на базе стоит ровно.
  final double Function() cameraAngle;

  /// Что видит игрок (TASK-262): остальная арена затемнена. null — видно всё.
  final SightCone? Function() sight;

  ArenaComponent({required this.view, this.gridStep = 100, this.cameraAngle = _upright, this.sight = _everything}) : super(priority: 0);

  static double _upright() => 0;
  static SightCone? _everything() => null;

  final _shade = Paint()..color = GamePalette.background.withValues(alpha: 0.62);

  final _floorPaint = Paint()..color = GamePalette.floor;
  final _outsidePaint = Paint()..color = GamePalette.outside;
  final _gridPaint = Paint()
    ..color = GamePalette.grid
    ..strokeWidth = 2;
  final _wallPaint = Paint()
    ..color = GamePalette.wall
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8;

  final _columnPaint = Paint()..color = GamePalette.column;
  final _base = Paint();
  late final _baseEdge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = _wallPaint.strokeWidth;

  /// Число прочности по командам: раскладывается заново, только когда изменилось.
  final Map<int, (int, TextPainter)> _labels = {};

  /// Сколько ещё видна вспышка попадания по базе (TASK-246), по командам, с.
  final Map<int, double> _flashes = {};
  final Map<int, int> _healths = {};
  static const double _flashTime = 0.2;

  /// Яркость вспышки базы команды, 0..1.
  double flash(int team) => (_flashes[team] ?? 0) / _flashTime;

  @override
  void update(double dt) {
    _flashes.updateAll((_, left) => math.max(0, left - dt));
    for (final base in view.value?.bases ?? const <BattleBase>[]) {
      if (base.health < (_healths[base.team] ?? 0)) _flashes[base.team] = _flashTime;
      _healths[base.team] = base.health;
    }
  }

  @override
  void render(Canvas canvas) {
    final state = view.value;
    if (state == null || state.mapWidth <= 0 || state.mapHeight <= 0) return;

    final w = state.mapWidth;
    final h = state.mapHeight;
    final center = Offset(w / 2, h / 2);
    final fullRadius = math.min(w, h) / 2;
    final radius = state.wallRadius;

    if (radius < fullRadius) {
      canvas.drawCircle(center, fullRadius, _outsidePaint);
    }
    canvas.drawCircle(center, radius, _floorPaint);

    // Сетка — только внутри круга: по ней видно движение и поворот мира.
    canvas.drawRawPoints(PointMode.lines, _gridLines(w, h, center, radius), _gridPaint);

    canvas.drawCircle(center, radius, _wallPaint);

    // Колонна (TASK-98): обводка — внутрь, чтобы видимый край был там же, где сервер считает стену.
    final column = state.columnRadius;
    if (column > 0) {
      canvas.drawCircle(center, column, _columnPaint);
      canvas.drawCircle(center, column - _wallPaint.strokeWidth / 2, _wallPaint);
    }

    // Колонны вразброс (TASK-150) — так же.
    for (final c in state.columns) {
      final at = Offset(c.center.x, c.center.y);
      canvas.drawCircle(at, c.radius, _columnPaint);
      canvas.drawCircle(at, c.radius - _wallPaint.strokeWidth / 2, _wallPaint);
    }

    final side = view.side;
    for (final base in state.bases) {
      if (!base.isBroken) _renderBase(canvas, base, GamePalette.team(base.team, side));
    }

    if (sight() case final cone?) {
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCircle(center: center, radius: fullRadius + _wallPaint.strokeWidth))
          ..addPolygon([for (final v in cone.outline) Offset(v.x, v.y)], true),
        _shade,
      );
    }
  }

  /// База (TASK-209): круг цвета команды, на нём полоса и число прочности. Обводка внутрь, как у колонн.
  void _renderBase(Canvas canvas, BattleBase base, Color color) {
    final width = _wallPaint.strokeWidth;
    final r = base.radius;

    canvas
      ..save()
      ..translate(base.center.x, base.center.y)
      ..rotate(cameraAngle())
      ..drawCircle(Offset.zero, r, _columnPaint)
      ..drawCircle(Offset.zero, r, _base..color = color.withValues(alpha: 0.35))
      ..drawCircle(Offset.zero, r - width / 2, _baseEdge..color = color);
    final hit = flash(base.team);
    if (hit > 0) canvas.drawCircle(Offset.zero, r, _base..color = Color.fromRGBO(255, 255, 255, 0.5 * hit));

    final bar = Rect.fromCenter(center: Offset(0, r * 0.22), width: r * 1.3, height: r * 0.16);
    final rounding = Radius.circular(bar.height / 2);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(bar.inflate(3), rounding), _base..color = GamePalette.background)
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(bar, rounding))
      ..drawRect(Rect.fromLTWH(bar.left, bar.top, bar.width * base.strength, bar.height), _base..color = color)
      ..restore();

    final label = _label(base, r * 0.36);
    label.paint(canvas, Offset(-label.width / 2, -label.height + r * 0.08));
    canvas.restore();
  }

  TextPainter _label(BattleBase base, double size) {
    final cached = _labels[base.team];
    if (cached != null && cached.$1 == base.health) return cached.$2;
    cached?.$2.dispose();
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '${base.health}',
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF)),
      ),
    )..layout();
    _labels[base.team] = (base.health, painter);
    return painter;
  }

  @override
  void onRemove() {
    for (final (_, painter) in _labels.values) {
      painter.dispose();
    }
    _labels.clear();
    super.onRemove();
  }

  /// Линии сетки — сразу хордами круга, без обрезки в каждом кадре (TASK-116); концы — под стеной.
  Float32List _gridLines(double w, double h, Offset center, double radius) {
    final lines = <double>[];

    for (double x = gridStep; x < w; x += gridStep) {
      final half = _halfChord(radius, x - center.dx);
      if (half > 0) lines.addAll([x, center.dy - half, x, center.dy + half]);
    }
    for (double y = gridStep; y < h; y += gridStep) {
      final half = _halfChord(radius, y - center.dy);
      if (half > 0) lines.addAll([center.dx - half, y, center.dx + half, y]);
    }

    return Float32List.fromList(lines);
  }

  static double _halfChord(double radius, double distance) =>
      distance.abs() < radius ? math.sqrt(radius * radius - distance * distance) : 0;
}
