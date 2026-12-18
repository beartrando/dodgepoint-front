import 'package:flutter/foundation.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/device/value_objects/device_id.dart';
import 'package:front/infrastructure/storage/secure_storage.dart';

/// ID устройства для анонимного входа.
///
/// Сохранённый ID используется, только если это UUID. Прежние версии клиента на
/// Android сохраняли номер прошивки (`Build.ID`), общий для многих телефонов, —
/// такой ID заменяется новым, без переноса аккаунта (TASK-1). ID с iOS
/// (`identifierForVendor`) и web — UUID и остаются как есть.
class DeviceService {
  static const deviceIdKey = 'device.id';

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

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

    if (stored != null && _uuid.hasMatch(stored)) {
      return DeviceId(stored);
    }

    final pending = _pending ??= _createAndStore();
    try {
      return DeviceId(await pending);
    } finally {
      if (identical(_pending, pending)) _pending = null;
    }
  }

  Future<String> _createAndStore() async {
    final deviceId = await _deviceIdProvider.getDeviceId();
    if (!_uuid.hasMatch(deviceId)) {
      throw StateError('Device ID provider returned a non-UUID ID');
    }
    await _storage.save(deviceIdKey, deviceId);
    return deviceId;
  }

  /// Забыть ID устройства (удаление аккаунта, TASK-74.15): следующий вход — новый ID.
  Future<void> forget() async {
    await _storage.delete(deviceIdKey);
  }

  @visibleForTesting
  static void resetForTest() => _pending = null;
}
