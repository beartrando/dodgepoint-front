import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';

/// Категория лутбокса (TASK-16). Оружие — печать ([WeaponVisuals]), остальные — кристаллы.
enum LootCategory { weapon, weaponModifier, characterModifier, arena }

/// Цвета и значки способностей, бонусов и редкостей (DODGEPOINT-37). Свои
/// ассеты: Material-значки и нарисованный магнит, без внешних картинок.
abstract final class BonusVisuals {
  /// Категория бонуса (TASK-16): модификаторы оружия, персонажа, арены.
  static LootCategory category(BonusKind kind) => switch (kind) {
    BonusKind.fireRate || BonusKind.multishot || BonusKind.blast || BonusKind.weaponBoost => LootCategory.weaponModifier,
    BonusKind.arenaGrow || BonusKind.arenaShrink => LootCategory.arena,
    _ => LootCategory.characterModifier,
  };

  /// Цвет категории — цвет кристалла на арене. Оружие — золото печати.
  /// Отличаются от цветов редкости (серый, синий, фиолетовый — ореол и искры).
  static Color categoryColor(LootCategory category) => switch (category) {
    LootCategory.weapon => const Color(0xFFFFC94D),
    LootCategory.weaponModifier => const Color(0xFFFF7043),
    LootCategory.characterModifier => const Color(0xFF66BB6A),
    LootCategory.arena => const Color(0xFFEC407A),
  };

  static Color rarity(Rarity rarity) => switch (rarity) {
    Rarity.rare => const Color(0xFF42A5F5),
    Rarity.epic => const Color(0xFFAB47BC),
    _ => const Color(0xFFB0BEC5),
  };

  static Color bonus(BonusKind kind) => switch (kind) {
    BonusKind.heart => const Color(0xFFEC407A),
    BonusKind.speed => const Color(0xFFFFEE58),
    BonusKind.fireRate => const Color(0xFFFFA726),
    BonusKind.shield => const Color(0xFF81D4FA),
    BonusKind.multishot => const Color(0xFF9CCC65),
    BonusKind.blast => const Color(0xFFFF7043),
    BonusKind.magnet => const Color(0xFFEF5350),
    BonusKind.arenaGrow => const Color(0xFF66BB6A),
    BonusKind.arenaShrink => const Color(0xFFE53935),
    BonusKind.weaponBoost => const Color(0xFFFFD54F),
    BonusKind.unknown => Colors.white,
  };

  /// Значок бонуса; магнит рисуется отдельно ([BonusIcon]).
  static IconData? icon(BonusKind kind) => switch (kind) {
    BonusKind.heart => Icons.favorite,
    BonusKind.speed => Icons.bolt,
    BonusKind.fireRate => Icons.keyboard_double_arrow_up,
    BonusKind.shield => Icons.shield,
    BonusKind.multishot => Icons.call_split,
    BonusKind.blast => Icons.flare,
    BonusKind.magnet => null,
    BonusKind.arenaGrow => Icons.open_in_full,
    BonusKind.arenaShrink => Icons.close_fullscreen,
    BonusKind.weaponBoost => Icons.upgrade,
    BonusKind.unknown => Icons.help_outline,
  };

  /// Подкова магнита в квадрате [box]: дуга внизу, ножки вверх, светлые полюса.
  static void paintMagnet(Canvas canvas, Rect box, Color color) {
    final w = box.width;
    Offset at(double x, double y) => box.topLeft + Offset(x, y);
    final stroke = w * 0.24;
    final body = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Rect.fromLTWH(box.left + w * 0.2, box.top + w * 0.3, w * 0.6, w * 0.6);

    canvas.drawArc(arc, 0, 3.14159, false, body);
    canvas.drawLine(Offset(arc.left, arc.center.dy), at(w * 0.2, w * 0.18), body);
    canvas.drawLine(Offset(arc.right, arc.center.dy), at(w * 0.8, w * 0.18), body);

    final tip = Paint()..color = const Color(0xFFE0E0E0);
    canvas.drawRect(Rect.fromCenter(center: at(w * 0.2, w * 0.14), width: stroke, height: w * 0.14), tip);
    canvas.drawRect(Rect.fromCenter(center: at(w * 0.8, w * 0.14), width: stroke, height: w * 0.14), tip);
  }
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
  void paint(Canvas canvas, Size size) => BonusVisuals.paintMagnet(canvas, Offset.zero & size, color);

  @override
  bool shouldRepaint(_MagnetPainter old) => old.color != color;
}
