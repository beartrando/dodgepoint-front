import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_list_item.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';

/// Карта арены в миниатюре (TASK-108): круг со стеной и сеткой; у арены с колонной —
/// колонна в центре, у арены с колоннами вразброс (TASK-150) — несколько колонн. Цвета — как в бою.
class ArenaIcon extends StatelessWidget {
  final ArenaKind arena;
  final double size;

  const ArenaIcon({super.key, required this.arena, this.size = 64});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ArenaPainter(arena));
}

class _ArenaPainter extends CustomPainter {
  /// Доля радиуса арены. В бою колонна вдвое меньше, на иконке её было бы плохо видно.
  static const double _column = 0.22;

  /// Колонны вразброс на иконке: всегда одни и те же места (в бою расстановка своя), доли радиуса.
  static const List<(double, double, double)> _scattered = [
    (-0.45, -0.35, 0.13),
    (0.4, -0.45, 0.11),
    (0.05, 0.05, 0.12),
    (-0.4, 0.42, 0.1),
    (0.48, 0.35, 0.13),
  ];
  static const int _cells = 6;

  final ArenaKind arena;

  const _ArenaPainter(this.arena);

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
    final column = Paint()..color = GamePalette.column;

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

    switch (arena) {
      case ArenaKind.open:
        break;
      case ArenaKind.column:
        canvas.drawCircle(center, radius * _column, column);
        canvas.drawCircle(center, radius * _column, wall);
      case ArenaKind.columns:
        final thin = Paint()
          ..color = GamePalette.wall
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke / 2;
        for (final (x, y, r) in _scattered) {
          final at = center + Offset(x, y) * radius;
          canvas.drawCircle(at, radius * r, column);
          canvas.drawCircle(at, radius * r, thin);
        }
    }
  }

  @override
  bool shouldRepaint(_ArenaPainter old) => old.arena != arena;
}
