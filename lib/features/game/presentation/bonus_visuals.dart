import 'package:flutter/material.dart';
import 'package:front/app_game.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Категория лутбокса (TASK-16). Оружие — печать ([WeaponVisuals]), остальные — кристаллы.
/// Снаряжение — временное и то, что остаётся на арене, в Shadow Commandos Zone (TASK-281).
enum LootCategory { weapon, weaponModifier, characterModifier, gear }

/// Цвета и значки способностей, бонусов и редкостей (DODGEPOINT-37). Свои
/// ассеты: Material-значки и нарисованный магнит, без внешних картинок.
abstract final class BonusVisuals {
  /// Категория бонуса (TASK-16): модификаторы оружия и персонажа.
  static LootCategory category(BonusKind kind) => switch (kind) {
    BonusKind.fireRate ||
    BonusKind.multishot ||
    BonusKind.blast ||
    BonusKind.weaponBoost ||
    BonusKind.haste ||
    BonusKind.sword => LootCategory.weaponModifier,
    BonusKind.view ||
    BonusKind.invisibility ||
    BonusKind.dash ||
    BonusKind.sense ||
    BonusKind.trap => LootCategory.gear,
    _ => LootCategory.characterModifier,
  };

  /// Цвет категории — цвет кристалла на арене. Оружие — золото печати.
  /// Жизнь и прочее для персонажа — красные, усиления оружия — зелёные (TASK-118).
  /// Отличаются от цветов редкости (серый, синий, фиолетовый — ореол и искры).
  static Color categoryColor(LootCategory category) => switch (category) {
    LootCategory.weapon => const Color(0xFFFFC94D),
    LootCategory.weaponModifier => const Color(0xFF66BB6A),
    LootCategory.characterModifier => const Color(0xFFF44336),
    LootCategory.gear => const Color(0xFF039BE5),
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
    BonusKind.weaponBoost => const Color(0xFFFFD54F),
    BonusKind.sword => const Color(0xFFCFD8DC),
    BonusKind.view => const Color(0xFF80DEEA),
    BonusKind.invisibility => const Color(0xFFB39DDB),
    BonusKind.dash => const Color(0xFFFFEE58),
    BonusKind.sense => const Color(0xFFFFAB91),
    BonusKind.trap => const Color(0xFFFF8A65),
    BonusKind.haste => const Color(0xFFFFA726),
    BonusKind.reveal => const Color(0xFFFFF59D),
    BonusKind.unknown => Colors.white,
  };

  /// Название бонуса (TASK-79).
  static String name(S s, BonusKind kind) => switch (kind) {
    BonusKind.heart => s.bonusHeart,
    BonusKind.speed => s.bonusSpeed,
    BonusKind.fireRate => s.bonusFireRate,
    BonusKind.shield => s.bonusShield,
    BonusKind.multishot => s.bonusMultishot,
    BonusKind.blast => s.bonusBlast,
    BonusKind.magnet => s.bonusMagnet,
    BonusKind.weaponBoost => s.bonusWeaponBoost,
    BonusKind.sword => '+1',
    BonusKind.view => s.bonusView,
    BonusKind.invisibility => s.bonusInvisibility,
    BonusKind.dash => s.bonusDash,
    BonusKind.sense => s.bonusSense,
    BonusKind.trap => s.bonusTrap,
    BonusKind.haste => s.bonusHaste,
    BonusKind.reveal || BonusKind.unknown => s.bonusUnknown,
  };

  /// Что даёт бонус стрелку и мечнику (TASK-79).
  static String info(S s, BonusKind kind) => switch (kind) {
    BonusKind.heart => s.bonusHeartInfo(appGame == AppGame.dodgepoint ? 5 : 1),
    BonusKind.speed => s.bonusSpeedInfo,
    BonusKind.fireRate => s.bonusFireRateInfo,
    BonusKind.shield => appGame == AppGame.shadowCommandos ? s.bonusShieldStrikeInfo : s.bonusShieldInfo,
    BonusKind.multishot => s.bonusMultishotInfo,
    BonusKind.blast => s.bonusBlastInfo,
    BonusKind.magnet => s.bonusMagnetInfo,
    BonusKind.weaponBoost => s.bonusWeaponBoostInfo(5),
    BonusKind.sword => s.bonusWeaponBoostInfo(5),
    BonusKind.view => s.bonusViewInfo,
    BonusKind.invisibility => s.bonusInvisibilityInfo,
    BonusKind.dash => s.bonusDashInfo,
    BonusKind.sense => s.bonusSenseInfo,
    BonusKind.trap => s.bonusTrapInfo,
    BonusKind.haste => s.bonusHasteInfo,
    BonusKind.reveal || BonusKind.unknown => s.bonusUnknownInfo,
  };

  /// Название и действие бонуса в бою на мечах (TASK-236); остальные — как у стрелка.
  static String swordName(S s, BonusKind kind) => switch (kind) {
    BonusKind.fireRate => s.arenaSpin,
    BonusKind.multishot => s.arenaGrow,
    _ => name(s, kind),
  };

  static String swordInfo(S s, BonusKind kind) => switch (kind) {
    BonusKind.fireRate => s.arenaSpinInfo,
    BonusKind.multishot => s.arenaGrowInfo,
    BonusKind.weaponBoost => s.arenaPowerInfo,
    BonusKind.shield => s.arenaShieldInfo,
    _ => info(s, kind),
  };

  /// Значок бонуса; магнит рисуется отдельно ([BonusIcon]). [swordsman] — действие бонуса на мечи (TASK-236).
  static IconData? icon(BonusKind kind, {bool swordsman = false}) => switch (kind) {
    BonusKind.fireRate when swordsman => Icons.autorenew,
    BonusKind.multishot when swordsman => Icons.open_in_full,
    BonusKind.heart => Icons.favorite,
    BonusKind.speed => Icons.bolt,
    BonusKind.fireRate => Icons.keyboard_double_arrow_up,
    BonusKind.shield => Icons.shield,
    BonusKind.multishot => Icons.call_split,
    BonusKind.blast => Icons.flare,
    BonusKind.magnet => null,
    BonusKind.weaponBoost => Icons.upgrade,
    BonusKind.sword => Icons.exposure_plus_1,
    BonusKind.view => Icons.visibility,
    BonusKind.invisibility => Icons.visibility_off,
    BonusKind.dash => Icons.directions_run,
    BonusKind.sense => Icons.sensors,
    BonusKind.trap => Icons.pan_tool,
    BonusKind.haste => Icons.keyboard_double_arrow_up,
    BonusKind.reveal => Icons.flash_on,
    BonusKind.unknown => Icons.help_outline,
  };

  /// Магнитная подкова в квадрате [box] (TASK-82): тело цвета [color], серебристые
  /// полюса, тёмный контур, наклон 45° — как привычный значок магнита.
  static void paintMagnet(Canvas canvas, Rect box, Color color) {
    final w = box.width;
    const outer = 0.33;
    const inner = 0.13;
    const cy = 0.56;
    const top = 0.14;
    const pole = 0.32;

    Offset at(double x, double y) => Offset(x * w, y * w);

    Path leg(double from, double to, double yTop, double yBottom) => Path()
      ..moveTo(at(0.5 + from, yTop).dx, at(0, yTop).dy)
      ..lineTo(at(0.5 + to, yTop).dx, at(0, yTop).dy)
      ..lineTo(at(0.5 + to, yBottom).dx, at(0, yBottom).dy)
      ..lineTo(at(0.5 + from, yBottom).dx, at(0, yBottom).dy)
      ..close();

    final body = Path()
      ..moveTo(at(0.5 - outer, top).dx, at(0, top).dy)
      ..lineTo(at(0.5 - outer, cy).dx, at(0, cy).dy)
      ..arcTo(Rect.fromCircle(center: at(0.5, cy), radius: outer * w), 3.14159265, -3.14159265, false)
      ..lineTo(at(0.5 + outer, top).dx, at(0, top).dy)
      ..lineTo(at(0.5 + inner, top).dx, at(0, top).dy)
      ..lineTo(at(0.5 + inner, cy).dx, at(0, cy).dy)
      ..arcTo(Rect.fromCircle(center: at(0.5, cy), radius: inner * w), 0, 3.14159265, false)
      ..lineTo(at(0.5 - inner, top).dx, at(0, top).dy)
      ..close();
    final poles = Path()
      ..addPath(leg(-outer, -inner, top, pole), Offset.zero)
      ..addPath(leg(inner, outer, top, pole), Offset.zero);
    final outline = Paint()
      ..color = const Color(0xFF1B1B1F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(box.center.dx, box.center.dy);
    canvas.rotate(-0.785398);
    canvas.scale(0.9);
    canvas.translate(-w / 2, -w / 2);
    canvas.drawPath(body, Paint()..color = color);
    canvas.drawPath(poles, Paint()..color = const Color(0xFFE6E9EE));
    canvas.drawPath(body, outline);
    canvas.drawLine(at(0.5 - outer, pole), at(0.5 - inner, pole), outline);
    canvas.drawLine(at(0.5 + inner, pole), at(0.5 + outer, pole), outline);
    canvas.restore();
  }
}

/// Значок бонуса заданного размера.
class BonusIcon extends StatelessWidget {
  final BonusKind kind;
  final double size;

  /// Действие бонуса на мечи (TASK-236).
  final bool swordsman;

  const BonusIcon(this.kind, {super.key, this.size = 20, this.swordsman = false});

  @override
  Widget build(BuildContext context) {
    final icon = BonusVisuals.icon(kind, swordsman: swordsman);
    final color = BonusVisuals.bonus(kind);
    if (icon != null) return Icon(icon, size: size, color: color);
    return CustomPaint(size: Size.square(size), painter: _MagnetPainter(color));
  }
}

/// Магнитная подкова (TASK-82).
class _MagnetPainter extends CustomPainter {
  final Color color;

  const _MagnetPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) => BonusVisuals.paintMagnet(canvas, Offset.zero & size, color);

  @override
  bool shouldRepaint(_MagnetPainter old) => old.color != color;
}
