import 'package:flutter/services.dart';

/// Ориентация экрана по настройке (TASK-117): вертикально или горизонтально, в любую из двух сторон.
Future<void> applyScreenOrientation({required bool landscape}) => SystemChrome.setPreferredOrientations(
  landscape ? const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : const [DeviceOrientation.portraitUp],
);
