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
///  - Сгруппированный (TASK-191) светится: чем больше в нём одинаковых, тем ярче и шире.
/// Каждый лутбокс покачивается со своей фазой, чтобы россыпь не двигалась строем.
/// Стоит низом вниз экрана при любом повороте камеры: рисунок поворачивается на
/// angle (угол камеры), как аватарки и ники.
///
/// Лутбоксов на арене до 150, поэтому каждый кадр они не строятся заново (TASK-89):
/// все детали один раз нарисованы в общую картинку ([_LootAtlas]) в том размере, в
/// котором видны на экране, а кадр — один вызов drawAtlas для всех видимых лутбоксов;
/// покачивание, пульс, кольца и искры — сдвиг, поворот, размер и цвет готовых деталей.
class LootArt {
  /// Дальше этого от центра (в радиусах лутбокса) ничего не рисуется.
  static const double extent = 2.0;

  /// До стольких одинаковых в группе она не светится (TASK-236).
  static const int plain = 20;

  /// Яркость свечения группы, 0..1: до [plain] — 0, дальше растёт без предела числа.
  static double glow(int count) => count > plain ? 1 - math.pow(count, -0.4).toDouble() : 0;

  /// Цвет свечения по числу одинаковых в группе (TASK-211, TASK-236): границы — числа Фибоначчи × 20.
  static Color glowColor(int count) => switch (count) {
    <= 40 => const Color(0xFF9AA3AD),
    <= 60 => const Color(0xFF2EE65C),
    <= 100 => const Color(0xFF2F8BFF),
    <= 160 => const Color(0xFFB04DFF),
    _ => const Color(0xFFFFFFFF),
  };

  /// Радиус свечения в радиусах лутбокса.
  static double _glowRadius(int count) => 2.0 + 1.8 * glow(count);

  /// Дальше этого от центра (в радиусах лутбокса) не рисуется ничего у лутбокса из [count].
  static double reach(int count) => count > plain ? _glowRadius(count) * 1.08 : extent;

  static final _paint = Paint()..filterQuality = FilterQuality.low;

  _LootAtlas? _atlas;

  /// Нарисовать [pickups] в точках [at]. [scale] — физических пикселей на единицу мира;
  /// [swordsman] — смотрит мечник: «взрыв» для него — «мечи» (TASK-178).
  void paint(Canvas canvas, List<(BattlePickup, Offset)> pickups, double time, {double angle = 0, double scale = 1, bool swordsman = false}) {
    if (pickups.isEmpty) return;

    final atlas = _atlasFor(pickups.first.$1.radius, scale);
    final batch = _Batch(atlas, angle);

    // Свечение — под всеми лутбоксами, чтобы не закрывало соседей.
    for (final (pickup, at) in pickups) {
      if (pickup.count > plain) _placeGlow(batch, pickup, at, time);
    }
    for (final (pickup, at) in pickups) {
      _place(batch, pickup, at, time, swordsman);
    }

    canvas.drawAtlas(atlas.image, batch.transforms, batch.rects, batch.colors, BlendMode.modulate, null, _paint);
  }

  void dispose() {
    _atlas?.image.dispose();
    _atlas = null;
  }

  /// Картинка перерисовывается, только если сменился размер лутбокса или масштаб экрана.
  _LootAtlas _atlasFor(double r, double scale) {
    final current = _atlas;
    if (current != null && current.radius == r && current.scale == scale) return current;

    current?.image.dispose();
    return _atlas = _LootAtlas(r, scale);
  }

  /// Свечение цветом по числу лутбоксов; дышит. Сам лутбокс от числа не меняется.
  void _placeGlow(_Batch batch, BattlePickup pickup, Offset at, double time) {
    final strength = glow(pickup.count);
    final size = pickup.radius / batch.atlas.radius * _glowRadius(pickup.count) / _LootAtlas.discRadius;
    final pulse = math.sin(time * 3 + (pickup.id.hashCode % 628) / 100);
    final color = glowColor(pickup.count);

    batch.origin = at;
    batch.add(_Part.glow, size: size * (1 + 0.06 * pulse), color: color.withValues(alpha: 0.45 + 0.55 * strength));
    batch.add(_Part.glow, size: size * 0.75, color: color.withValues(alpha: 0.95 * strength));
  }

  /// Мечнику бонусы стрельбы значат другое (TASK-178, TASK-236) — и значок другой.
  static Object _bonusPart(BonusKind bonus, bool swordsman) => switch (bonus) {
    BonusKind.blast when swordsman => _Part.blades,
    BonusKind.fireRate when swordsman => _Part.spin,
    BonusKind.multishot when swordsman => _Part.grow,
    _ => bonus,
  };

  void _place(_Batch batch, BattlePickup pickup, Offset at, double time, bool swordsman) {
    final phase = (pickup.id.hashCode % 628) / 100;
    final own = time + phase;
    final r = pickup.radius;
    final size = r / batch.atlas.radius;
    final rarity = BonusVisuals.rarity(pickup.rarity);
    final body = Offset(0, math.sin(time * 2.2 + phase) * r * 0.15);

    batch.origin = at;

    // Тень на земле и мягкий ореол редкости; у мечника редкостей нет, светится только группа (TASK-236).
    final pulse = 0.5 + 0.5 * math.sin(time * 3 + phase);
    batch.add(_Part.shadow, size: size);
    if (!swordsman) {
      batch.add(
        _Part.disc,
        size: size * (1.55 + 0.1 * pulse) / _LootAtlas.discRadius,
        color: rarity.withValues(alpha: 0.10 + 0.06 * pulse),
      );
      batch.add(_Part.disc, size: size * 1.15 / _LootAtlas.discRadius, color: rarity.withValues(alpha: 0.12));
    }

    if (pickup.isWeapon) {
      // Кольца: редкости и, у основного, роли — навстречу друг другу.
      final primary = pickup.role == WeaponRole.primary;

      batch.add(primary ? _Part.primaryRing : _Part.ring, offset: body, size: size, turn: own * 0.9, color: rarity);
      if (primary) {
        batch.add(
          _Part.outerRing,
          offset: body,
          size: size,
          turn: -own * 0.6,
          color: WeaponVisuals.role(pickup.role).withValues(alpha: 0.7),
        );
      }
      batch.add(_LootAtlas.weaponKey(pickup), offset: body, size: size);
    } else {
      batch.add(_bonusPart(pickup.bonus, swordsman), offset: body, size: size, turn: math.sin(own * 1.3) * 0.08);
    }

    // Искры вокруг редкого (3) и эпического (6) лутбокса.
    final sparkles = switch (pickup.rarity) {
      Rarity.rare => 3,
      Rarity.epic => 6,
      _ => 0,
    };
    for (var i = 0; i < sparkles; i++) {
      final a = own * 1.6 + i * 2 * math.pi / sparkles;

      batch.add(
        _Part.sparkle,
        offset: body + Offset(math.cos(a), math.sin(a) * 0.6) * r * 1.7,
        size: size * (0.16 + 0.06 * math.sin(own * 5 + i)) / _LootAtlas.sparkleRadius,
        color: rarity,
      );
    }
  }
}

/// Общие детали лутбоксов; белые — цвет задаётся при выводе.
enum _Part { shadow, disc, glow, ring, primaryRing, outerRing, sparkle, blades, spin, grow }

/// Детали одного кадра для drawAtlas; порядок добавления — порядок рисования.
class _Batch {
  static const _white = Color(0xFFFFFFFF);

  final _LootAtlas atlas;
  final double _angle;
  final double _cos;
  final double _sin;

  final List<RSTransform> transforms = [];
  final List<Rect> rects = [];
  final List<Color> colors = [];

  /// Центр лутбокса в мире.
  Offset origin = Offset.zero;

  _Batch(this.atlas, this._angle) : _cos = math.cos(_angle), _sin = math.sin(_angle);

  /// [offset] — от центра лутбокса в осях экрана.
  void add(Object part, {Offset offset = Offset.zero, double size = 1, double turn = 0, Color color = _white}) {
    transforms.add(
      RSTransform.fromComponents(
        rotation: _angle + turn,
        scale: size / atlas.scale,
        anchorX: atlas.cell / 2,
        anchorY: atlas.cell / 2,
        translateX: origin.dx + offset.dx * _cos - offset.dy * _sin,
        translateY: origin.dy + offset.dx * _sin + offset.dy * _cos,
      ),
    );
    rects.add(atlas.rect(part));
    colors.add(color);
  }
}

/// Картинка со всеми деталями лутбоксов радиуса [radius]: клетка на деталь, центр детали — центр клетки.
class _LootAtlas {
  static const int _columns = 7;

  /// Радиус круга ореола и половина искры в картинке, в радиусах лутбокса.
  static const double discRadius = 1.65;
  static const double sparkleRadius = 0.22;

  final double radius;

  /// Пикселей картинки на единицу мира.
  final double scale;

  /// Сторона клетки, пикселей.
  final double cell;

  final Map<Object, Rect> _rects = {};
  late final Image image;

  _LootAtlas(this.radius, this.scale) : cell = (radius * LootArt.extent * 2 * scale).ceilToDouble() {
    final painters = <Object, void Function(Canvas)>{
      _Part.shadow: (c) => c.drawOval(
        Rect.fromCenter(center: Offset(0, radius * 0.95), width: radius * 1.6, height: radius * 0.45),
        Paint()..color = const Color(0x55000000),
      ),
      _Part.disc: (c) => c.drawCircle(Offset.zero, radius * discRadius, Paint()..color = const Color(0xFFFFFFFF)),
      _Part.glow: (c) => c.drawCircle(
        Offset.zero,
        radius * discRadius,
        Paint()
          ..shader = Gradient.radial(Offset.zero, radius * discRadius, const [
            Color(0xFFFFFFFF),
            Color(0xB3FFFFFF),
            Color(0x00FFFFFF),
          ], const [0, 0.45, 1]),
      ),
      _Part.ring: (c) => _dashedRing(c, radius * 1.25, 8),
      _Part.primaryRing: (c) => _dashedRing(c, radius * 1.25, 10),
      _Part.outerRing: (c) => _dashedRing(c, radius * 1.45, 14),
      _Part.sparkle: (c) => _sparkle(c, radius * sparkleRadius),
      _Part.blades: (c) => _crystal(c, radius, BonusKind.blast, blades: true),
      _Part.spin: (c) => _crystal(c, radius, BonusKind.fireRate, icon: BonusVisuals.icon(BonusKind.fireRate, swordsman: true)),
      _Part.grow: (c) => _crystal(c, radius, BonusKind.multishot, icon: BonusVisuals.icon(BonusKind.multishot, swordsman: true)),
      for (final bonus in BonusKind.values)
        bonus: (c) => bonus == BonusKind.magnet ? _magnet(c, radius) : _crystal(c, radius, bonus),
      for (final role in WeaponRole.values) ...{
        for (final skin in SwordSkin.values) (role, skin): (c) => _sigil(c, radius, role, null, skin),
        for (final pattern in WeaponPattern.values)
          if (pattern != WeaponPattern.unknown) (role, pattern): (c) => _sigil(c, radius, role, pattern),
      },
    };

    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    var i = 0;

    for (final MapEntry(:key, value: paint) in painters.entries) {
      final rect = Rect.fromLTWH(i % _columns * cell, i ~/ _columns * cell, cell, cell);

      _rects[key] = rect;
      canvas.save();
      canvas.clipRect(rect);
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.scale(scale);
      paint(canvas);
      canvas.restore();
      i++;
    }

    final picture = recorder.endRecording();
    image = picture.toImageSync((_columns * cell).toInt(), ((i / _columns).ceil() * cell).toInt());
    picture.dispose();
  }

  Rect rect(Object part) => _rects[part]!;

  /// Печать оружия; мечи — без паттерна.
  static Object weaponKey(BattlePickup pickup) => pickup.isSwords ? (pickup.role, pickup.swordSkin) : (pickup.role, pickup.weapon);

  /// Кристалл бонуса: вытянутый шестигранник с гранями и бликом, знак бонуса внутри.
  /// Цвет кристалла — категория бонуса (TASK-16), знак — белый.
  static void _crystal(Canvas canvas, double r, BonusKind bonus, {bool blades = false, IconData? icon}) {
    final color = BonusVisuals.categoryColor(BonusVisuals.category(bonus));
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

    if (blades) {
      WeaponVisuals.paintSwordsGlyph(canvas, Offset(0, -r * 0.05), r * 1.3, const Color(0xFFFFFFFF));
    } else {
      _bonusSign(canvas, Offset(0, -r * 0.05), r * 0.95, bonus, icon: icon);
    }
  }

  /// Лутбокс-магнит (TASK-87): сам лутбокс — крупная красная подкова, а не кристалл.
  static void _magnet(Canvas canvas, double r) => BonusVisuals.paintMagnet(
    canvas,
    Rect.fromCenter(center: Offset.zero, width: r * 2.6, height: r * 2.6),
    BonusVisuals.bonus(BonusKind.magnet),
  );

  /// Печать оружия: щит роли и схема паттерна, у мечей ([pattern] нет) — их знак.
  static void _sigil(Canvas canvas, double r, WeaponRole role, WeaponPattern? pattern, [SwordSkin skin = SwordSkin.rock]) {
    final primary = role == WeaponRole.primary;
    final roleColor = WeaponVisuals.role(role);
    final shape = Path();
    final sides = primary ? 6 : 4;
    final radius = r * (primary ? 1.05 : 1.1);

    for (var i = 0; i < sides; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / sides;
      final v = Offset(math.cos(a), math.sin(a)) * radius;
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
    if (pattern == null) {
      // Мечи — камень, ножницы или бумага (TASK-141).
      WeaponVisuals.paintSwordKindGlyph(canvas, Offset.zero, r * 1.25, skin, roleColor);
    } else {
      WeaponVisuals.paintGlyph(canvas, Offset.zero, r * 1.25, pattern, roleColor);
    }
  }

  static void _dashedRing(Canvas canvas, double radius, int dashes) {
    final paint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final step = 2 * math.pi / dashes;

    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * step, step * 0.55, false, paint);
    }
  }

  static void _sparkle(Canvas canvas, double s) => canvas.drawPath(
    Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.3, 0)
      ..lineTo(0, s)
      ..lineTo(-s * 0.3, 0)
      ..close()
      ..moveTo(-s, 0)
      ..lineTo(0, s * 0.3)
      ..lineTo(s, 0)
      ..lineTo(0, -s * 0.3)
      ..close(),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  /// Знак бонуса белым: значок Material; магнит — нарисованная цветная подкова (TASK-82).
  static void _bonusSign(Canvas canvas, Offset c, double size, BonusKind bonus, {IconData? icon}) {
    icon ??= BonusVisuals.icon(bonus);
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

  static TextPainter _icon(IconData icon, double size) => TextPainter(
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

  static Color _shade(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
