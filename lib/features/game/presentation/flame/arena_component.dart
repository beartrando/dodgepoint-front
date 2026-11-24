import 'dart:ui';

import 'package:flame/components.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Пол, сетка и стены арены в мировых координатах; размер — из снимка битвы.
class ArenaComponent extends Component {
  final BattleView view;
  final double gridStep;

  ArenaComponent({required this.view, this.gridStep = 100}) : super(priority: 0);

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
    final state = view.value;
    if (state == null || state.mapWidth <= 0 || state.mapHeight <= 0) return;

    final w = state.mapWidth;
    final h = state.mapHeight;
    final rect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(rect, _floorPaint);
    for (double v = gridStep; v < w; v += gridStep) {
      canvas.drawLine(Offset(v, 0), Offset(v, h), _gridPaint);
    }
    for (double v = gridStep; v < h; v += gridStep) {
      canvas.drawLine(Offset(0, v), Offset(w, v), _gridPaint);
    }
    canvas.drawRect(rect, _wallPaint);
  }
}
