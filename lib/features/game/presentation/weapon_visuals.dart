import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Вид оружия (DODGEPOINT-38): значок паттерна стрельбы — схема того, как летят
/// снаряды («вперёд» — вверх), цвет роли и название. Свои ассеты, без картинок.
abstract final class WeaponVisuals {
  /// Основное — золото, второстепенное — бирюза.
  static Color role(WeaponRole role) => switch (role) {
    WeaponRole.primary => const Color(0xFFFFC94D),
    _ => const Color(0xFF4DD0E1),
  };

  static String name(S s, WeaponPattern pattern) => switch (pattern) {
    WeaponPattern.single => s.weaponSingle,
    WeaponPattern.spread => s.weaponSpread,
    WeaponPattern.triple => s.weaponTriple,
    WeaponPattern.laser => s.weaponLaser,
    WeaponPattern.rocketSalvo => s.weaponRocketSalvo,
    WeaponPattern.doubleShot => s.weaponDouble,
    WeaponPattern.cross => s.weaponCross,
    WeaponPattern.spiral => s.weaponSpiral,
    WeaponPattern.wave => s.weaponWave,
    WeaponPattern.unknown => '?',
  };

  /// Короткое описание оружия (TASK-55, подсказка в тренировке).
  static String info(S s, WeaponPattern pattern) => switch (pattern) {
    WeaponPattern.single => s.weaponSingleInfo,
    WeaponPattern.spread => s.weaponSpreadInfo,
    WeaponPattern.triple => s.weaponTripleInfo,
    WeaponPattern.laser => s.weaponLaserInfo,
    WeaponPattern.rocketSalvo => s.weaponRocketSalvoInfo,
    WeaponPattern.doubleShot => s.weaponDoubleInfo,
    WeaponPattern.cross => s.weaponCrossInfo,
    WeaponPattern.spiral => s.weaponSpiralInfo,
    WeaponPattern.wave => s.weaponWaveInfo,
    WeaponPattern.unknown => '',
  };

  /// Вид мечей (TASK-170): камень, ножницы, бумага — и кого бьёт.
  static String skinName(S s, SwordSkin skin) => switch (skin) {
        SwordSkin.rock => s.skinRock,
        SwordSkin.scissors => s.skinScissors,
        SwordSkin.paper => s.skinPaper,
        SwordSkin.blade => s.weaponSwords,
      };

  static String skinInfo(S s, SwordSkin skin) => switch (skin) {
        SwordSkin.rock => s.skinRockInfo,
        SwordSkin.scissors => s.skinScissorsInfo,
        SwordSkin.paper => s.skinPaperInfo,
        SwordSkin.blade => s.skinBladeInfo,
      };

  /// Зелёный бонус мечнику (TASK-170): +1 меч его вида.
  static String plusOne(S s, SwordSkin skin) => switch (skin) {
        SwordSkin.rock => s.plusRock,
        SwordSkin.scissors => s.plusScissors,
        SwordSkin.paper => s.plusPaper,
        SwordSkin.blade => s.plusBlade,
      };

  /// Название оружия (TASK-56: у мечей паттерна нет).
  static String weaponName(S s, {required WeaponPattern pattern, required bool swords}) =>
      swords ? s.weaponSwords : name(s, pattern);

  static String weaponInfo(S s, {required WeaponPattern pattern, required bool swords}) =>
      swords ? s.weaponSwordsInfo : info(s, pattern);

  /// Значок мечей (TASK-56): два скрещённых клинка в круге диаметром [size].
  static void paintSwordsGlyph(Canvas canvas, Offset center, double size, Color color) {
    final r = size / 2;
    final blade = Paint()
      ..color = color
      ..strokeWidth = math.max(1.4, size * 0.1)
      ..strokeCap = StrokeCap.round;
    for (final a in [math.pi / 4, -math.pi / 4]) {
      final dir = Offset(math.sin(a), -math.cos(a));
      final side = Offset(-dir.dy, dir.dx);
      final hilt = center - dir * r * 0.55;
      canvas.drawLine(hilt, center + dir * r * 0.8, blade);
      canvas.drawLine(hilt - side * r * 0.25, hilt + side * r * 0.25, blade);
    }
  }

  /// Значок вида мечей (TASK-141) в круге диаметром [size]: камень, ножницы, бумага.
  static void paintSwordKindGlyph(Canvas canvas, Offset center, double size, SwordSkin skin, Color color) {
    final r = size / 2;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size * 0.09)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (skin) {
      case SwordSkin.blade:
        paintSwordsGlyph(canvas, center, size, color);
      case SwordSkin.rock:
        canvas.drawPath(
          Path()
            ..moveTo(center.dx - r * 0.75, center.dy + r * 0.35)
            ..lineTo(center.dx - r * 0.55, center.dy - r * 0.35)
            ..lineTo(center.dx - r * 0.05, center.dy - r * 0.6)
            ..lineTo(center.dx + r * 0.6, center.dy - r * 0.3)
            ..lineTo(center.dx + r * 0.75, center.dy + r * 0.3)
            ..lineTo(center.dx + r * 0.2, center.dy + r * 0.6)
            ..lineTo(center.dx - r * 0.4, center.dy + r * 0.6)
            ..close(),
          fill,
        );
      case SwordSkin.scissors:
        for (final side in const [-1.0, 1.0]) {
          canvas
            ..drawCircle(center + Offset(-r * 0.5, side * r * 0.42), r * 0.22, line)
            ..drawLine(center + Offset(-r * 0.32, side * r * 0.3), center + Offset(r * 0.8, -side * r * 0.35), line);
        }
      case SwordSkin.paper:
        final fold = r * 0.35;
        canvas
          ..drawPath(
            Path()
              ..moveTo(center.dx - r * 0.5, center.dy - r * 0.7)
              ..lineTo(center.dx + r * 0.5 - fold, center.dy - r * 0.7)
              ..lineTo(center.dx + r * 0.5, center.dy - r * 0.7 + fold)
              ..lineTo(center.dx + r * 0.5, center.dy + r * 0.7)
              ..lineTo(center.dx - r * 0.5, center.dy + r * 0.7)
              ..close(),
            line,
          );
        for (final y in const [-0.2, 0.15, 0.45]) {
          canvas.drawLine(center + Offset(-r * 0.28, y * r), center + Offset(r * 0.28, y * r), line..strokeWidth = math.max(1, size * 0.06));
        }
    }
  }

  /// Значок паттерна в круге диаметром [size] с центром [center].
  static void paintGlyph(Canvas canvas, Offset center, double size, WeaponPattern pattern, Color color) {
    final r = size / 2;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size * 0.09)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;
    final tip = size * 0.1;
    final base = center + Offset(0, r * 0.75);

    void ray(Offset from, double angle, double length) {
      final dir = Offset(math.sin(angle), -math.cos(angle));
      final end = from + dir * length;
      canvas.drawLine(from, end, line);
      canvas.drawCircle(end, tip, dot);
    }

    switch (pattern) {
      case WeaponPattern.single:
        ray(base, 0, r * 1.4);
      case WeaponPattern.triple:
        for (final a in [-0.32, 0.0, 0.32]) {
          ray(base, a, r * 1.4);
        }
      case WeaponPattern.spread:
        for (var i = -2; i <= 2; i++) {
          ray(base, i * 0.36, r * 1.3);
        }
      case WeaponPattern.doubleShot:
        for (final dx in [-r * 0.35, r * 0.35]) {
          ray(base + Offset(dx, 0), 0, r * 1.4);
        }
      case WeaponPattern.cross:
        for (var i = 0; i < 4; i++) {
          ray(center, i * math.pi / 2, r * 0.8);
        }
      case WeaponPattern.laser:
        final glow = Paint()
          ..color = color.withValues(alpha: 0.35)
          ..strokeWidth = size * 0.3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(base, center - Offset(0, r * 0.8), glow);
        canvas.drawLine(base, center - Offset(0, r * 0.8), line..strokeWidth = size * 0.1);
      case WeaponPattern.rocketSalvo:
        for (final a in [-0.45, 0.0, 0.45]) {
          final dir = Offset(math.sin(a), -math.cos(a));
          final side = Offset(-dir.dy, dir.dx);
          final nose = base + dir * r * 1.45;
          final tail = base + dir * r * 0.55;
          canvas.drawLine(base + dir * r * 0.2, tail, line);
          canvas.drawPath(
            Path()
              ..moveTo(nose.dx, nose.dy)
              ..lineTo(tail.dx + side.dx * tip * 1.6, tail.dy + side.dy * tip * 1.6)
              ..lineTo(tail.dx - side.dx * tip * 1.6, tail.dy - side.dy * tip * 1.6)
              ..close(),
            dot,
          );
        }
      case WeaponPattern.spiral:
        final path = Path()..moveTo(center.dx, center.dy);
        for (var t = 0.0; t <= 1.0; t += 0.02) {
          final a = t * math.pi * 3.2;
          final rr = t * r * 0.85;
          path.lineTo(center.dx + math.cos(a) * rr, center.dy + math.sin(a) * rr);
        }
        canvas.drawPath(path, line);
      case WeaponPattern.wave:
        for (final phase in [0.0, math.pi]) {
          final path = Path();
          for (var t = 0.0; t <= 1.0; t += 0.04) {
            final p = Offset(center.dx + math.sin(t * math.pi * 3 + phase) * r * 0.4, base.dy - t * r * 1.5);
            t == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(path, line);
        }
      case WeaponPattern.unknown:
        canvas.drawCircle(center, r * 0.5, line);
    }
  }
}

/// Значок паттерна оружия.
class WeaponGlyph extends StatelessWidget {
  final WeaponPattern pattern;
  final Color color;
  final double size;

  /// Мечи (TASK-56) вместо паттерна.
  final bool swords;

  const WeaponGlyph(this.pattern, {super.key, required this.color, this.size = 20, this.swords = false});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GlyphPainter(pattern, color, swords));
}

class _GlyphPainter extends CustomPainter {
  final WeaponPattern pattern;
  final Color color;
  final bool swords;

  const _GlyphPainter(this.pattern, this.color, this.swords);

  @override
  void paint(Canvas canvas, Size size) => swords
      ? WeaponVisuals.paintSwordsGlyph(canvas, size.center(Offset.zero), size.shortestSide, color)
      : WeaponVisuals.paintGlyph(canvas, size.center(Offset.zero), size.shortestSide, pattern, color);

  @override
  bool shouldRepaint(_GlyphPainter old) => old.pattern != pattern || old.color != color || old.swords != swords;
}
