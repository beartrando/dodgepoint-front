import 'package:flutter/material.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Карта арены в миниатюре (TASK-108): круг со стеной и сеткой, у арены с колонной —
/// колонна в центре. Цвета — как в бою.
class ArenaIcon extends StatelessWidget {
  final bool hasColumn;
  final double size;

  const ArenaIcon({super.key, required this.hasColumn, this.size = 64});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ArenaPainter(hasColumn));
}

class _ArenaPainter extends CustomPainter {
  /// Доля радиуса арены. В бою колонна вдвое меньше, на иконке её было бы плохо видно.
  static const double _column = 0.22;
  static const int _cells = 6;

  final bool hasColumn;

  const _ArenaPainter(this.hasColumn);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final stroke = size.shortestSide / 24;
    final radius = (size.shortestSide - stroke) / 2;
    final wall = Paint()
      ..color = GamePalette.wall
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final grid = Paint()
      ..color = GamePalette.grid
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius, Paint()..color = GamePalette.floor);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
    for (var i = 1; i < _cells; i++) {
      final x = size.width * i / _cells;
      final y = size.height * i / _cells;

      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    canvas.restore();
    canvas.drawCircle(center, radius, wall);

    if (hasColumn) {
      canvas.drawCircle(center, radius * _column, Paint()..color = GamePalette.column);
      canvas.drawCircle(center, radius * _column, wall);
    }
  }

  @override
  bool shouldRepaint(_ArenaPainter old) => old.hasColumn != hasColumn;
}
