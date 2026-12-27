import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/presentation/flame/sword_skins.dart';

/// Мечи всех участников одним вызовом (TASK-116): каждый вид меча (TASK-125) один раз
/// рисуется в общую картинку в том размере, в котором виден на экране, а кадр — один
/// drawAtlas на все клинки. Полные ряды — тоже по мечу (TASK-155): готовая картинка ряда
/// (TASK-142) — большая почти прозрачная текстура, её растеризация в разы дороже клинков.
class SwordArt {
  static final _paint = Paint()..filterQuality = FilterQuality.low;

  final _swords = _Sprites();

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
    required double scale,
  }) {
    if (scale <= 0) return;
    final atlas = _swords.isEmpty ? _atlasFor(radius, extra, scale) : _atlas!;
    final k = radius * size / atlas.radius / atlas.scale;
    final scos = cos * k;
    final ssin = sin * k;

    _swords.add(atlas.cell(skin, power, wounded: wounded), at, scos, ssin);
  }

  void flush(Canvas canvas) {
    if (_swords.isEmpty) return;

    _swords.flush(canvas, _atlas!.image, _paint);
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

/// Клетка общей картинки и точка меча в ней — от левого верхнего угла клетки, пикселей.
typedef _Cell = ({Rect rect, Offset anchor});

/// Спрайты кадра для одного drawRawAtlas: числа сразу в буферах, которые живут между кадрами, —
/// без объекта на каждый меч, их бывают тысячи.
class _Sprites {
  Float32List _transforms = Float32List(256);
  Float32List _rects = Float32List(256);
  int _length = 0;

  bool get isEmpty => _length == 0;

  /// [cell] — точкой меча в [at], повёрнут и сжат: [scos], [ssin] — косинус и синус, умноженные на масштаб.
  void add(_Cell cell, Offset at, double scos, double ssin) {
    if (_length == _transforms.length) {
      _transforms = Float32List(_length * 2)..setAll(0, _transforms);
      _rects = Float32List(_length * 2)..setAll(0, _rects);
    }
    final (:rect, :anchor) = cell;
    final i = _length;

    // Как RSTransform.fromComponents.
    _transforms[i] = scos;
    _transforms[i + 1] = ssin;
    _transforms[i + 2] = at.dx - scos * anchor.dx + ssin * anchor.dy;
    _transforms[i + 3] = at.dy - ssin * anchor.dx - scos * anchor.dy;
    _rects[i] = rect.left;
    _rects[i + 1] = rect.top;
    _rects[i + 2] = rect.right;
    _rects[i + 3] = rect.bottom;
    _length += 4;
  }

  void flush(Canvas canvas, Image image, Paint paint) {
    if (isEmpty) return;
    canvas.drawRawAtlas(image, Float32List.sublistView(_transforms, 0, _length),
        Float32List.sublistView(_rects, 0, _length), null, null, null, paint);
    _length = 0;
  }
}

/// Клетки: строки — вид, целый и раненый; столбцы — цвет руки (TASK-216), у меча он один.
/// Меч смотрит вправо. Клетка — впритык к рисунку: прозрачные точки тоже стоят
/// времени отрисовки, а на экране бывают тысячи мечей.
class _SwordAtlas {
  final double radius;
  final double extra;
  final double scale;
  final List<_Cell> _cells = [];

  late final Image image;

  _SwordAtlas(this.radius, this.extra, this.scale) {
    final shape = SwordShape(radius, extra);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    var (top, right) = (0.0, 1.0);

    // Место под рисунок [bounds] (в единицах меча, точка меча — в нуле) и сам рисунок.
    _Cell put(double left, Rect bounds, void Function() paint) {
      final rect = Rect.fromLTWH(left, top, (bounds.width * scale).ceilToDouble() + 2, (bounds.height * scale).ceilToDouble() + 2);
      final anchor = Offset(1 - bounds.left * scale, rect.height / 2);

      canvas
        ..save()
        ..clipRect(rect)
        ..translate(rect.left + anchor.dx, rect.top + anchor.dy)
        ..scale(scale);
      paint();
      canvas.restore();
      right = math.max(right, rect.right);
      return (rect: rect, anchor: anchor);
    }

    for (final skin in SwordSkin.values) {
      for (final wounded in const [false, true]) {
        final row = <_Cell>[];
        for (final power in HandPower.values) {
          row.add(skin == SwordSkin.blade && row.isNotEmpty
              ? row.first
              : put(row.isEmpty ? 0 : row.last.rect.right, shape.bounds(skin),
                  () => shape.paint(canvas, skin, power: power, wounded: wounded)));
        }
        _cells.addAll(row);
        top = row.first.rect.bottom;
      }
    }

    final picture = recorder.endRecording();
    image = picture.toImageSync(right.ceil(), math.max(1, top.ceil()));
    picture.dispose();
  }

  _Cell cell(SwordSkin skin, HandPower power, {required bool wounded}) =>
      _cells[(skin.index * 2 + (wounded ? 1 : 0)) * HandPower.values.length + power.index];
}
