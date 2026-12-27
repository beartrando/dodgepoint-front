import 'package:flutter/foundation.dart';
import 'package:front/infrastructure/device/providers/android_device_id_provider.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/device/providers/ios_device_id_provider.dart';
import 'package:front/infrastructure/device/providers/web_device_id_provider.dart';

DeviceIdProvider createDeviceIdProvider() {
  if (kIsWeb) {
    return WebDeviceIdProvider();
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return AndroidDeviceIdProvider();

    case TargetPlatform.iOS:
      return IosDeviceIdProvider();

    // Windows, Linux, macOS (TASK-173): как в браузере — случайный, хранится на устройстве.
    case TargetPlatform.windows:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.fuchsia:
      return WebDeviceIdProvider();
  }
}
