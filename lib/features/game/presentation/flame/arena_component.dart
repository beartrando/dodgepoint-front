import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Пол, сетка и стена круглой арены в мировых координатах. Арена — круг,
/// вписанный в mapWidth × mapHeight из снимка (так её считает сервер); стена — на радиусе
/// из снимка (арена не сужается, TASK-148). В центре может стоять колонна, а могут — колонны вразброс (TASK-150).
class ArenaComponent extends Component {
  final BattleView view;
  final double gridStep;

  ArenaComponent({required this.view, this.gridStep = 100}) : super(priority: 0);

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
