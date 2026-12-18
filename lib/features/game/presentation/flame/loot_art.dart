import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart' show HSLColor, IconData, TextPainter, TextSpan, TextStyle, TextDirection;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';

/// Лутбоксы на арене (DODGEPOINT-38): содержимое видно издалека, и это не шар и
/// не коробка.
///  - Бонус — парящий кристалл цвета бонуса с гранями и его знаком внутри.
///  - Оружие — светящаяся печать: основное — золотой шестигранник в двойном кольце,
///    второстепенное — бирюзовый ромб в одинарном; внутри — схема паттерна стрельбы.
///  - Редкость — цвет ореола и вращающихся колец; у редкого и эпического вокруг
///    кружат искры (3 и 6).
/// Каждый лутбокс покачивается со своей фазой, чтобы россыпь не двигалась строем.
/// Стоит низом вниз экрана при любом повороте камеры: рисунок поворачивается на
/// [paint] angle (угол камеры), как аватарки и ники.
class LootArt {
  final Map<int, TextPainter> _icons = {};

  void paint(Canvas canvas, Offset at, double r, BattlePickup pickup, double time, {double angle = 0}) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    _paintUpright(canvas, r, pickup, time);
    canvas.restore();
  }

  void _paintUpright(Canvas canvas, double r, BattlePickup pickup, double time) {
    const center = Offset.zero;
    final phase = (pickup.id.hashCode % 628) / 100;
    final bob = math.sin(time * 2.2 + phase) * r * 0.15;
    final p = center.translate(0, bob);
    final rarity = BonusVisuals.rarity(pickup.rarity);

    _aura(canvas, center, r, rarity, time, phase);

    if (pickup.isWeapon) {
      _sigil(canvas, p, r, pickup, rarity, time + phase);
    } else if (pickup.bonus == BonusKind.magnet) {
      _magnet(canvas, p, r, time + phase);
    } else {
      _crystal(canvas, p, r, pickup.bonus, time + phase);
    }

    _sparkles(canvas, p, r, pickup.rarity, rarity, time + phase);
  }

  /// Мягкий ореол редкости и тень на земле.
  void _aura(Canvas canvas, Offset c, double r, Color rarity, double time, double phase) {
    final pulse = 0.5 + 0.5 * math.sin(time * 3 + phase);
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, r * 0.95), width: r * 1.6, height: r * 0.45),
      Paint()..color = const Color(0x55000000),
    );
    canvas.drawCircle(c, r * (1.55 + 0.1 * pulse), Paint()..color = rarity.withValues(alpha: 0.10 + 0.06 * pulse));
    canvas.drawCircle(c, r * 1.15, Paint()..color = rarity.withValues(alpha: 0.12));
  }

  /// Кристалл бонуса: вытянутый шестигранник с гранями и бликом, знак бонуса внутри.
  /// Цвет кристалла — категория бонуса (TASK-16), знак — белый.
  void _crystal(Canvas canvas, Offset c, double r, BonusKind bonus, double time) {
    final color = BonusVisuals.categoryColor(BonusVisuals.category(bonus));
    final sway = math.sin(time * 1.3) * 0.08;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(sway);

    final top = Offset(0, -r * 1.3);
    final bottom = Offset(0, r * 1.1);
    final ul = Offset(-r * 0.85, -r * 0.35);
    final ur = Offset(r * 0.85, -r * 0.35);
    final ll = Offset(-r * 0.7, r * 0.45);
    final lr = Offset(r * 0.7, r * 0.45);
    final gem = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(ur.dx, ur.dy)
      ..lineTo(lr.dx, lr.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(ll.dx, ll.dy)
      ..lineTo(ul.dx, ul.dy)
      ..close();

    canvas.drawPath(gem, Paint()..color = _shade(color, -0.25));
    // Светлая левая грань и блик сверху.
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(0, 0)
        ..lineTo(ll.dx, ll.dy)
        ..lineTo(ul.dx, ul.dy)
        ..close(),
      Paint()..color = color,
    );
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(ul.dx * 0.55, ul.dy * 0.9)
        ..lineTo(0, -r * 0.45)
        ..close(),
      Paint()..color = const Color(0x99FFFFFF),
    );
    final edge = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(top, Offset.zero, edge);
    canvas.drawLine(Offset.zero, bottom, edge);
    canvas.drawPath(
      gem,
      edge
        ..color = const Color(0xAA000000)
        ..strokeWidth = 1.5,
    );

    _bonusSign(canvas, Offset(0, -r * 0.05), r * 0.95, bonus);
    canvas.restore();
  }

  /// Лутбокс-магнит (TASK-87): сам лутбокс — крупная красная подкова, а не кристалл.
  void _magnet(Canvas canvas, Offset c, double r, double time) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.sin(time * 1.3) * 0.08);
    BonusVisuals.paintMagnet(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: r * 2.6, height: r * 2.6),
      BonusVisuals.bonus(BonusKind.magnet),
    );
    canvas.restore();
  }

  /// Печать оружия: кольца редкости, щит роли, схема паттерна.
  void _sigil(Canvas canvas, Offset c, double r, BattlePickup pickup, Color rarity, double time) {
    final primary = pickup.role == WeaponRole.primary;
    final roleColor = WeaponVisuals.role(pickup.role);

    _dashedRing(canvas, c, r * 1.25, rarity, time * 0.9, primary ? 10 : 8);
    if (primary) _dashedRing(canvas, c, r * 1.45, roleColor.withValues(alpha: 0.7), -time * 0.6, 14);

    final shape = Path();
    final sides = primary ? 6 : 4;
    final radius = r * (primary ? 1.05 : 1.1);
    for (var i = 0; i < sides; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / sides;
      final v = c + Offset(math.cos(a), math.sin(a)) * radius;
      i == 0 ? shape.moveTo(v.dx, v.dy) : shape.lineTo(v.dx, v.dy);
    }
    shape.close();

    canvas.drawPath(shape, Paint()..color = const Color(0xDD10161F));
    canvas.drawPath(
      shape,
      Paint()
        ..color = roleColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    if (pickup.isSwords) {
      WeaponVisuals.paintSwordsGlyph(canvas, c, r * 1.25, roleColor);
    } else {
      WeaponVisuals.paintGlyph(canvas, c, r * 1.25, pickup.weapon, roleColor);
    }
  }

  void _dashedRing(Canvas canvas, Offset c, double radius, Color color, double angle, int dashes) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: c, radius: radius);
    final step = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, angle + i * step, step * 0.55, false, paint);
    }
  }

  /// Искры вокруг редкого (3) и эпического (6) лутбокса.
  void _sparkles(Canvas canvas, Offset c, double r, Rarity rarity, Color color, double time) {
    final count = switch (rarity) {
      Rarity.rare => 3,
      Rarity.epic => 6,
      _ => 0,
    };
    final paint = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      final a = time * 1.6 + i * 2 * math.pi / count;
      final p = c + Offset(math.cos(a), math.sin(a) * 0.6) * r * 1.7;
      final s = r * (0.16 + 0.06 * math.sin(time * 5 + i));
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - s)
          ..lineTo(p.dx + s * 0.3, p.dy)
          ..lineTo(p.dx, p.dy + s)
          ..lineTo(p.dx - s * 0.3, p.dy)
          ..close()
          ..moveTo(p.dx - s, p.dy)
          ..lineTo(p.dx, p.dy + s * 0.3)
          ..lineTo(p.dx + s, p.dy)
          ..lineTo(p.dx, p.dy - s * 0.3)
          ..close(),
        paint,
      );
    }
  }

  /// Знак бонуса белым: значок Material; магнит — нарисованная цветная подкова (TASK-82).
  void _bonusSign(Canvas canvas, Offset c, double size, BonusKind bonus) {
    final icon = BonusVisuals.icon(bonus);
    if (icon == null) {
      BonusVisuals.paintMagnet(
        canvas,
        Rect.fromCenter(center: c, width: size, height: size),
        BonusVisuals.bonus(BonusKind.magnet),
      );
      return;
    }
    final painter = _icon(icon, size);
    painter.paint(canvas, c - Offset(painter.width / 2, painter.height / 2));
  }

  TextPainter _icon(IconData icon, double size) {
    final key = Object.hash(icon.codePoint, size.round());
    return _icons.putIfAbsent(key, () {
      return TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: size,
            color: const Color(0xFFFFFFFF),
            shadows: const [Shadow(color: Color(0x99000000), blurRadius: 2)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    });
  }

  static Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
