import 'dart:math' as math;
import 'dart:ui';

/// Мечи всех участников одним вызовом (TASK-116): меч один раз рисуется в картинку
/// в том размере, в котором виден на экране, а кадр — один drawAtlas на все клинки.
class SwordArt {
  static const Color wholeColor = Color(0xFFE0F2F1);
  static const Color woundedColor = Color(0xFFFF8A80);
  static const Color guardColor = Color(0xFFFFC94D);

  static final _paint = Paint()..filterQuality = FilterQuality.low;

  final List<RSTransform> _transforms = [];
  final List<Rect> _rects = [];

  _SwordAtlas? _atlas;

  /// Клинок в точке [at] под углом [angle] от владельца; [radius] — радиус меча,
  /// [extra] — на сколько клинок длиннее двух радиусов; [scale] — физических пикселей на единицу мира. Рисуется в [flush], порядок — порядок добавления.
  void add(Offset at, double angle, double radius, {double extra = 0, required bool wounded, required double scale}) {
    if (scale <= 0) return;
    final atlas = _transforms.isEmpty ? _atlasFor(radius, extra, scale) : _atlas!;

    _transforms.add(
      RSTransform.fromComponents(
        rotation: angle,
        scale: radius / atlas.radius / atlas.scale,
        anchorX: atlas.anchorX,
        anchorY: atlas.cell.height / 2,
        translateX: at.dx,
        translateY: at.dy,
      ),
    );
    _rects.add(Offset(0, wounded ? atlas.cell.height : 0) & atlas.cell);
  }

  void flush(Canvas canvas) {
    if (_transforms.isEmpty) return;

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

/// Две клетки друг под другом: целый меч и раненый. Меч смотрит вправо. Клетка — впритык
/// к рисунку: прозрачные точки тоже стоят времени отрисовки.
class _SwordAtlas {
  final double radius;
  final double extra;
  final double scale;

  /// Размер клетки и положение точки меча от её левого края, пикселей.
  final Size cell;
  final double anchorX;
  late final Image image;

  _SwordAtlas(this.radius, this.extra, this.scale)
    : cell = Size(
        ((radius * 2.4 + extra + _blade(radius)) * scale).ceilToDouble() + 2,
        ((radius * 1.2 + _guard(radius)) * scale).ceilToDouble() + 2,
      ),
      anchorX = (radius * 1.1 + _blade(radius) / 2) * scale + 1 {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);

    for (final (i, color) in const [SwordArt.wholeColor, SwordArt.woundedColor].indexed) {
      canvas
        ..save()
        ..translate(anchorX, cell.height * (i + 0.5))
        ..scale(scale);
      _paintSword(canvas, radius, extra, color);
      canvas.restore();
    }

    final picture = recorder.endRecording();
    image = picture.toImageSync(cell.width.toInt(), (cell.height * 2).toInt());
    picture.dispose();
  }

  static double _blade(double r) => math.max(2.5, r * 0.45);
  static double _guard(double r) => math.max(2, r * 0.3);

  static void _paintSword(Canvas canvas, double r, double extra, Color color) {
    final hilt = Offset(-r * 1.1, 0);

    canvas.drawLine(
      hilt,
      Offset(r * 1.3 + extra, 0),
      Paint()
        ..color = color
        ..strokeWidth = _blade(r)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      hilt.translate(0, -r * 0.6),
      hilt.translate(0, r * 0.6),
      Paint()
        ..color = SwordArt.guardColor
        ..strokeWidth = _guard(r)
        ..strokeCap = StrokeCap.round,
    );
  }
}
