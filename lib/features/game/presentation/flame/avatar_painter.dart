import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/profile/ui/widgets/profile_avatar_view.dart';

/// Рисует аватарку профиля внутри круга на canvas Flame: пресет — иконка на
/// цветном круге, Gravatar — картинка (грузится один раз и кэшируется).
/// Пока картинка не загрузилась или если аватарки нет — ничего не рисует
/// и возвращает false, чтобы вызывающий оставил обычный кружок.
class AvatarPainter {
  static const _iconColor = Color(0xFFFFFFFF);

  final Map<String, ui.Image> _images = {};
  final Set<String> _loading = {};
  final Map<String, TextPainter> _icons = {};

  /// [angle] — поворот содержимого, чтобы иконка стояла ровно при вращении камеры.
  bool paint(Canvas canvas, ProfileAvatar? avatar, Offset center, double radius, double angle) {
    if (avatar == null || avatar.isNone || radius <= 0) return false;

    final presetIndex = avatar.presetIndex;
    final preset = presetIndex == null ? null : AvatarPreset.all[presetIndex];
    if (preset != null) {
      canvas.drawCircle(center, radius, Paint()..color = preset.color);
      _paintIcon(canvas, preset.icon, center, radius, angle);
      return true;
    }

    final url = avatar.gravatarUrl(size: 128);
    if (url == null) return false;

    final image = _images[url];
    if (image == null) {
      _load(url);
      return false;
    }

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..translate(-center.dx, -center.dy);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      rect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
    return true;
  }

  void _paintIcon(Canvas canvas, IconData icon, Offset center, double radius, double angle) {
    final fontSize = (radius * 1.2).roundToDouble();
    final painter = _icons.putIfAbsent(
      '${icon.codePoint}:$fontSize',
      () => TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: fontSize,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: _iconColor,
          ),
        ),
      )..layout(),
    );

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  /// Картинка, один раз обрезанная по кругу: в кадре обрезать уже не нужно (TASK-116).
  static ui.Image _round(ui.Image image) {
    final rect = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..clipPath(Path()..addOval(rect))
      ..drawImage(image, Offset.zero, Paint());
    final picture = recorder.endRecording();
    final result = picture.toImageSync(image.width, image.height);
    picture.dispose();

    return result;
  }

  void _load(String url) {
    if (!_loading.add(url)) return;

    final stream = NetworkImage(url).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        _images[url] = _round(info.image);
        info.dispose();
        stream.removeListener(listener);
      },
      // Ошибка загрузки: остаётся обычный кружок, повторно не грузим.
      onError: (_, _) => stream.removeListener(listener),
    );
    stream.addListener(listener);
  }
}
