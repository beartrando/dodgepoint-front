import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Готовый звук — сразу на динамик, кусок за куском без щелей (PcmOutput.kt). Только Android.
class PcmOutput {
  static const MethodChannel _channel = MethodChannel('dodgepoint/pcm');

  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  const PcmOutput();

  Future<void> open(int rate) => _channel.invokeMethod('open', rate);

  Future<void> write(Int16List samples) => _channel.invokeMethod('write', Uint8List.sublistView(samples));

  /// Сколько отсчётов ещё не прозвучало.
  Future<int> queued() async => await _channel.invokeMethod<int>('queued') ?? 0;

  Future<void> setPaused(bool paused) => _channel.invokeMethod('pause', paused);

  Future<void> close() => _channel.invokeMethod('close');
}
