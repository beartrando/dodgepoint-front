import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Static arena: floor, grid and walls. Drawn in world coordinates.
class ArenaComponent extends Component {
  final double arenaSize;
  final double gridStep;

  ArenaComponent({required this.arenaSize, this.gridStep = 100})
    : super(priority: 0);

  final _floorPaint = Paint()..color = GamePalette.floor;
  final _gridPaint = Paint()
    ..color = GamePalette.grid
    ..strokeWidth = 2;
  final _wallPaint = Paint()
    ..color = GamePalette.wall
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8;

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, arenaSize, arenaSize);
    canvas.drawRect(rect, _floorPaint);
    for (double v = gridStep; v < arenaSize; v += gridStep) {
      canvas.drawLine(Offset(v, 0), Offset(v, arenaSize), _gridPaint);
      canvas.drawLine(Offset(0, v), Offset(arenaSize, v), _gridPaint);
    }
    canvas.drawRect(rect, _wallPaint);
  }
}
