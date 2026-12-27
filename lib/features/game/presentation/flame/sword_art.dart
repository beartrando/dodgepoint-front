import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';

/// Мечи всех участников одним вызовом (TASK-116): каждый вид меча (TASK-125) один раз
/// рисуется в общую картинку в том размере, в котором виден на экране, а кадр — один
/// drawAtlas на все клинки. Полные ряды — тоже по мечу (TASK-155): готовая картинка ряда
/// (TASK-142) — большая почти прозрачная текстура, её растеризация в разы дороже клинков.
class SwordArt {
  static final _paint = Paint()..filterQuality = FilterQuality.low;

  final List<RSTransform> _transforms = [];
  final List<Rect> _rects = [];

  /// Свечение усиленных мечей (TASK-236) — под всеми мечами кадра.
  final List<RSTransform> _glowTransforms = [];
  final List<Rect> _glowRects = [];

  _SwordAtlas? _atlas;

  /// Клинок в точке [at] под углом [angle] от владельца; [radius] — радиус меча,
  /// [extra] — на сколько клинок длиннее двух радиусов; [scale] — физических пикселей
  /// на единицу мира; [size] — во сколько раз меч меньше (ряды мечей, TASK-135).
  /// Рисуется в [flush], порядок — порядок добавления.
  void add(
    Offset at,
    double angle,
    double radius, {
    SwordSkin skin = SwordSkin.rock,
    HandPower power = HandPower.equal,
    double extra = 0,
    double size = 1,
    required bool wounded,
    required double scale,
  }) => addDirected(at, math.cos(angle), math.sin(angle), radius,
      skin: skin, power: power, extra: extra, size: size, wounded: wounded, scale: scale);

  /// То же, что [add], с уже посчитанными косинусом и синусом угла (TASK-155): мечи ряда
  /// стоят поровну, их направления считаются поворотом на шаг, без тригонометрии на каждый.
  void addDirected(
    Offset at,
    double cos,
    double sin,
    double radius, {
    SwordSkin skin = SwordSkin.rock,
    HandPower power = HandPower.equal,
    double extra = 0,
    double size = 1,
    required bool wounded,
    bool glowing = false,
    required double scale,
  }) {
    if (scale <= 0) return;
    final atlas = _transforms.isEmpty ? _atlasFor(radius, extra, scale) : _atlas!;
    final cell = atlas.cell(skin, power, wounded: wounded);
    final k = radius * size / atlas.radius / atlas.scale;
    final scos = cos * k;
    final ssin = sin * k;
    final anchorY = cell.height / 2;

    // Как RSTransform.fromComponents, без повторного cos/sin.
    _transforms.add(RSTransform(
      scos,
      ssin,
      at.dx - scos * atlas.anchorX + ssin * anchorY,
      at.dy - ssin * atlas.anchorX - scos * anchorY,
    ));
    _rects.add(cell);

    if (glowing) {
      final (glow, x) = skin == SwordSkin.blade ? atlas.bladeGlow : atlas.handGlow;
      final y = glow.height / 2;

      _glowTransforms.add(RSTransform(scos, ssin, at.dx - scos * x + ssin * y, at.dy - ssin * x - scos * y));
      _glowRects.add(glow);
    }
  }

  void flush(Canvas canvas) {
    if (_transforms.isEmpty) return;

    if (_glowTransforms.isNotEmpty) {
      canvas.drawAtlas(_atlas!.image, _glowTransforms, _glowRects, null, null, null, _paint);
      _glowTransforms.clear();
      _glowRects.clear();
    }
    canvas.drawAtlas(_atlas!.image, _transforms, _rects, null, null, null, _paint);
    _transforms.clear();
    _rects.clear();
  }

  void dispose() {
    _atlas?.image.dispose();
    _atlas = null;
  }

  /// Картинка перерисовывается, только если сменился размер меча или масштаб экрана.
  _SwordAtlas _atlasFor(double radius, double extra, double scale) {
    final current = _atlas;
    if (current != null && current.radius == radius && current.extra == extra && current.scale == scale) return current;

    current?.image.dispose();
    return _atlas = _SwordAtlas(radius, extra, scale);
  }
}

/// Клетки: строки — вид, целый и раненый; столбцы — цвет руки (TASK-216), у меча он один. Меч смотрит вправо. Клетка —
/// впритык к рисунку: прозрачные точки тоже стоят времени отрисовки.
class _SwordAtlas {
  final double radius;
  final double extra;
  final double scale;

  /// Положение точки меча от левого края клетки, пикселей.
  final double anchorX;
  final List<Rect> _cells = [];

  /// Белое свечение: клетка и точка меча от её левого края. У меча — вытянутое, шире него на
  /// [_glowMargin] с каждой стороны; у руки — круглое вокруг неё.
  late final (Rect, double) bladeGlow;
  late final (Rect, double) handGlow;
  late final Image image;

  double get _glowMargin => radius * 0.9;

  _SwordAtlas(this.radius, this.extra, this.scale)
    : anchorX =
          (-SwordShape(radius, extra).start +
                  SwordShape(radius, extra).width / 2) *
              scale +
          1 {
    final shape = SwordShape(radius, extra);
    final width = ((shape.length + shape.width) * scale).ceilToDouble() + 2;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    var top = 0.0;

    for (final skin in SwordSkin.values) {
      final height = (shape.height(skin) * scale).ceilToDouble() + 2;

      for (final wounded in const [false, true]) {
        for (final power in HandPower.values) {
          final column = skin == SwordSkin.blade ? 0 : power.index;
          final cell = Rect.fromLTWH(column * width, top, width, height);
          _cells.add(cell);
          if (column != power.index) continue;
          canvas
            ..save()
            ..clipRect(cell)
            ..translate(cell.left + anchorX, top + height / 2)
            ..scale(scale);
          shape.paint(canvas, skin, power: power, wounded: wounded);
          canvas.restore();
        }
        top += height;
      }
    }

    final margin = _glowMargin * scale;
    final reach = shape.length * 0.52 * scale;

    bladeGlow = _light(canvas, Offset(0, top), Size(width + 2 * margin, radius * 1.5 * scale + 2 * margin), solid: 0.5,
        anchorX: anchorX + margin);
    handGlow = _light(canvas, Offset(0, bladeGlow.$1.bottom), Size.square(2 * reach), solid: 0.7,
        anchorX: reach - (shape.start + shape.length / 2) * scale);

    final picture = recorder.endRecording();
    image = picture.toImageSync(
      math.max(1, [width * HandPower.values.length, bladeGlow.$1.width, handGlow.$1.width].reduce(math.max).toInt()),
      math.max(1, handGlow.$1.bottom.toInt()),
    );
    picture.dispose();
  }

  static (Rect, double) _light(Canvas canvas, Offset at, Size size, {required double solid, required double anchorX}) {
    final cell = Rect.fromLTWH(at.dx, at.dy, size.width.ceilToDouble(), size.height.ceilToDouble());

    canvas
      ..save()
      ..clipRect(cell)
      ..translate(cell.center.dx, cell.center.dy)
      ..scale(cell.width / 2, cell.height / 2)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            1,
            const [Color(0xE6FFFFFF), Color(0xB3FFFFFF), Color(0x00FFFFFF)],
            [0, solid, 1],
          ),
      )
      ..restore();
    return (cell, anchorX);
  }

  Rect cell(SwordSkin skin, HandPower power, {required bool wounded}) =>
      _cells[(skin.index * 2 + (wounded ? 1 : 0)) * HandPower.values.length + power.index];
}
