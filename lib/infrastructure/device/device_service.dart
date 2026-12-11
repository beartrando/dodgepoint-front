import 'package:flutter/foundation.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/device/value_objects/device_id.dart';
import 'package:front/infrastructure/storage/secure_storage.dart';

/// ID устройства для анонимного входа.
///
/// Текущий ID хранится под [deviceIdKey]. Под [legacyDeviceIdKey] лежит ID,
/// который сохраняли прежние версии клиента (на Android это был номер прошивки,
/// общий для многих телефонов). Он отдаётся как [getLegacyDeviceId], пока вход
/// с переносом не прошёл, затем удаляется через [forgetLegacyDeviceId].
class DeviceService {
  static const deviceIdKey = 'device.id.v2';
  static const legacyDeviceIdKey = 'device.id';

  /// Общий на процесс: несколько экземпляров (auth, серверный лог) при первом
  /// запуске не должны сгенерировать и сохранить разные ID.
  static Future<String>? _pending;

  final DeviceIdProvider _deviceIdProvider;
  final SecureStorage _storage;

  DeviceService({
    required DeviceIdProvider deviceIdProvider,
    required SecureStorage storage,
  }) : _deviceIdProvider = deviceIdProvider,
       _storage = storage;

  Future<DeviceId> getDeviceId() async {
    final stored = await _storage.read(deviceIdKey);

    if (stored != null && stored.isNotEmpty) {
      return DeviceId(stored);
    }

    final pending = _pending ??= _createAndStore();
    try {
      return DeviceId(await pending);
    } finally {
      if (identical(_pending, pending)) _pending = null;
    }
  }

  Future<DeviceId?> getLegacyDeviceId() async {
    final legacy = await _storage.read(legacyDeviceIdKey);
    if (legacy == null || legacy.trim().isEmpty) return null;
    return DeviceId(legacy);
  }

  Future<void> forgetLegacyDeviceId() => _storage.delete(legacyDeviceIdKey);

  Future<String> _createAndStore() async {
    final deviceId = await _deviceIdProvider.getDeviceId();
    if (deviceId.trim().isEmpty) {
      throw StateError('Device ID provider returned an empty ID');
    }
    await _storage.save(deviceIdKey, deviceId);
    return deviceId;
  }

  @visibleForTesting
  static void resetForTest() => _pending = null;
}
