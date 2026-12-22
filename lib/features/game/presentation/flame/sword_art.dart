import 'dart:math' as math;
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';

/// Мечи всех участников одним вызовом (TASK-116): каждый вид меча (TASK-125) один раз
/// рисуется в общую картинку в том размере, в котором виден на экране, а кадр — один
/// drawAtlas на все клинки.
class SwordArt {
  static final _paint = Paint()..filterQuality = FilterQuality.low;

  final List<RSTransform> _transforms = [];
  final List<Rect> _rects = [];

  _SwordAtlas? _atlas;

  /// Полные ряды (TASK-142): ряд целиком — одна готовая картинка, кадр её только поворачивает.
  final Map<Object, Image> _rings = {};
  final List<(Image, Offset, double, double)> _ringDraws = [];

  /// Сколько картинок рядов держать: на экране редко больше нескольких разных.
  static const int _ringCache = 48;

  /// Клинок в точке [at] под углом [angle] от владельца; [radius] — радиус меча,
  /// [extra] — на сколько клинок длиннее двух радиусов; [scale] — физических пикселей
  /// на единицу мира; [size] — во сколько раз меч меньше (ряды мечей, TASK-135).
  /// Рисуется в [flush], порядок — порядок добавления.
  void add(
    Offset at,
    double angle,
    double radius, {
    SwordSkin skin = SwordSkin.rock,
    double extra = 0,
    double size = 1,
    required bool wounded,
    required double scale,
  }) {
    if (scale <= 0) return;
    final atlas = _transforms.isEmpty
        ? _atlasFor(radius, extra, scale)
        : _atlas!;
    final cell = atlas.cell(skin, wounded: wounded);

    _transforms.add(
      RSTransform.fromComponents(
        rotation: angle,
        scale: radius * size / atlas.radius / atlas.scale,
        anchorX: atlas.anchorX,
        anchorY: cell.height / 2,
        translateX: at.dx,
        translateY: at.dy,
      ),
    );
    _rects.add(cell);
  }

  /// Полный ряд [count] одинаковых целых мечей вокруг [center], первый — под углом [phase];
  /// [hilt] — рукоять от центра. Рисуется в [flush] до отдельных мечей.
  void addRing(
    Offset center,
    double phase, {
    required int count,
    required double hilt,
    required double radius,
    required SwordSkin skin,
    required double extra,
    required double size,
    required double scale,
  }) {
    if (scale <= 0 || count <= 0) return;
    final atlas = _atlasFor(radius, extra, scale);
    final key = (skin, count, hilt, radius, extra, size, scale);
    var image = _rings.remove(key);

    image ??= _ring(atlas, count, hilt, radius, skin, size, scale);
    _rings[key] = image;
    while (_rings.length > _ringCache) {
      final oldest = _rings.keys.first;
      _rings.remove(oldest)!.dispose();
    }
    _ringDraws.add((image, center, phase, scale));
  }

  Image _ring(_SwordAtlas atlas, int count, double hilt, double radius, SwordSkin skin, double size, double scale) {
    final shape = SwordShape(radius, atlas.extra);
    final outer = hilt + (shape.length + shape.width) * size + 2;
    final side = (2 * outer * scale).ceilToDouble();
    final c = side / 2;
    final cell = atlas.cell(skin, wounded: false);
    final transforms = <RSTransform>[];
    final rects = <Rect>[];

    for (var i = 0; i < count; i++) {
      final angle = i * 2 * math.pi / count;
      final at = (hilt + radius * size) * scale;

      transforms.add(RSTransform.fromComponents(
        rotation: angle,
        scale: radius * size / atlas.radius,
        anchorX: atlas.anchorX,
        anchorY: cell.height / 2,
        translateX: c + math.cos(angle) * at,
        translateY: c + math.sin(angle) * at,
      ));
      rects.add(cell);
    }

    final recorder = PictureRecorder();
    Canvas(recorder).drawAtlas(atlas.image, transforms, rects, null, null, null, _paint);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(math.max(1, side.toInt()), math.max(1, side.toInt()));
    picture.dispose();
    return image;
  }

  void flush(Canvas canvas) {
    for (final (image, center, phase, scale) in _ringDraws) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(phase)
        ..scale(1 / scale)
        ..drawImage(image, Offset(-image.width / 2, -image.height / 2), _paint)
        ..restore();
    }
    _ringDraws.clear();
    if (_transforms.isEmpty) return;

    canvas.drawAtlas(
      _atlas!.image,
      _transforms,
      _rects,
      null,
      null,
      null,
      _paint,
    );
    _transforms.clear();
    _rects.clear();
  }

  void dispose() {
    _atlas?.image.dispose();
    _atlas = null;
    _disposeRings();
  }

  void _disposeRings() {
    for (final image in _rings.values) {
      image.dispose();
    }
    _rings.clear();
  }

  /// Картинка перерисовывается, только если сменился размер меча или масштаб экрана.
  _SwordAtlas _atlasFor(double radius, double extra, double scale) {
    final current = _atlas;
    if (current != null &&
        current.radius == radius &&
        current.extra == extra &&
        current.scale == scale)
      return current;

    current?.image.dispose();
    // Картинки рядов нарисованы из прежнего атласа.
    _ringDraws.clear();
    _disposeRings();
    return _atlas = _SwordAtlas(radius, extra, scale);
  }
}

/// Клетки друг под другом: на каждый вид — целый меч и раненый. Меч смотрит вправо. Клетка —
/// впритык к рисунку: прозрачные точки тоже стоят времени отрисовки.
class _SwordAtlas {
  final double radius;
  final double extra;
  final double scale;

  /// Положение точки меча от левого края клетки, пикселей.
  final double anchorX;
  final List<Rect> _cells = [];
  late final Image image;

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
        _cells.add(Rect.fromLTWH(0, top, width, height));
        canvas
          ..save()
          ..clipRect(_cells.last)
          ..translate(anchorX, top + height / 2)
          ..scale(scale);
        shape.paint(canvas, skin, wounded: wounded);
        canvas.restore();
        top += height;
      }
    }

    final picture = recorder.endRecording();
    image = picture.toImageSync(
      math.max(1, width.toInt()),
      math.max(1, top.toInt()),
    );
    picture.dispose();
  }

  Rect cell(SwordSkin skin, {required bool wounded}) =>
      _cells[skin.index * 2 + (wounded ? 1 : 0)];
}
