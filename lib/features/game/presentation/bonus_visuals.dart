import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';

/// Цвета и значки способностей, бонусов и редкостей (DODGEPOINT-37). Свои
/// ассеты: Material-значки и нарисованный магнит, без внешних картинок.
abstract final class BonusVisuals {
  static Color rarity(Rarity rarity) => switch (rarity) {
    Rarity.rare => const Color(0xFF42A5F5),
    Rarity.epic => const Color(0xFFAB47BC),
    _ => const Color(0xFFB0BEC5),
  };

  static Color bonus(BonusKind kind) => switch (kind) {
    BonusKind.heart => const Color(0xFFEC407A),
    BonusKind.speed => const Color(0xFFFFEE58),
    BonusKind.charge => const Color(0xFF26C6DA),
    BonusKind.fireRate => const Color(0xFFFFA726),
    BonusKind.shield => const Color(0xFF81D4FA),
    BonusKind.multishot => const Color(0xFF9CCC65),
    BonusKind.blast => const Color(0xFFFF7043),
    BonusKind.magnet => const Color(0xFFEF5350),
    BonusKind.unknown => Colors.white,
  };

  /// Значок бонуса; магнит рисуется отдельно ([BonusIcon]).
  static IconData? icon(BonusKind kind) => switch (kind) {
    BonusKind.heart => Icons.favorite,
    BonusKind.speed => Icons.bolt,
    BonusKind.charge => Icons.battery_charging_full,
    BonusKind.fireRate => Icons.keyboard_double_arrow_up,
    BonusKind.shield => Icons.shield,
    BonusKind.multishot => Icons.call_split,
    BonusKind.blast => Icons.flare,
    BonusKind.magnet => null,
    BonusKind.unknown => Icons.help_outline,
  };

  static IconData ability(AbilityKind kind) => switch (kind) {
    AbilityKind.shot => Icons.my_location,
    AbilityKind.volley => Icons.wifi,
    AbilityKind.unknown => Icons.circle_outlined,
  };

  static const abilityColor = Color(0xFFFFD54F);
}

/// Значок бонуса заданного размера.
class BonusIcon extends StatelessWidget {
  final BonusKind kind;
  final double size;

  const BonusIcon(this.kind, {super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    final icon = BonusVisuals.icon(kind);
    final color = BonusVisuals.bonus(kind);
    if (icon != null) return Icon(icon, size: size, color: color);
    return CustomPaint(size: Size.square(size), painter: _MagnetPainter(color));
  }
}

/// Подкова магнита: дуга с полюсами.
class _MagnetPainter extends CustomPainter {
  final Color color;

  const _MagnetPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final stroke = w * 0.24;
    final body = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final rect = Rect.fromLTWH(w * 0.2, w * 0.3, w * 0.6, w * 0.6);

    // Дуга внизу и две ножки вверх.
    canvas.drawArc(rect, 0, 3.14159, false, body);
    canvas.drawLine(Offset(rect.left, rect.center.dy), Offset(rect.left, w * 0.18), body);
    canvas.drawLine(Offset(rect.right, rect.center.dy), Offset(rect.right, w * 0.18), body);

    final tip = Paint()..color = const Color(0xFFE0E0E0);
    canvas.drawRect(Rect.fromCenter(center: Offset(rect.left, w * 0.14), width: stroke, height: w * 0.14), tip);
    canvas.drawRect(Rect.fromCenter(center: Offset(rect.right, w * 0.14), width: stroke, height: w * 0.14), tip);
  }

  @override
  bool shouldRepaint(_MagnetPainter old) => old.color != color;
}
