import 'package:device_info_plus/device_info_plus.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:uuid/uuid.dart';

/// iOS: `identifierForVendor`; если система его не отдала (бывает до первой
/// разблокировки после перезагрузки) — случайный UUID, а не пустая строка,
/// иначе все такие устройства попадут в один аккаунт.
class IosDeviceIdProvider implements DeviceIdProvider {
  final Future<String?> Function() _vendorId;
  final Uuid _uuid;

  IosDeviceIdProvider({
    DeviceInfoPlugin? deviceInfo,
    Future<String?> Function()? vendorId,
    Uuid? uuid,
  }) : _vendorId =
           vendorId ??
           (() async => (await (deviceInfo ?? DeviceInfoPlugin()).iosInfo)
               .identifierForVendor),
       _uuid = uuid ?? const Uuid();

  @override
  Future<String> getDeviceId() async {
    final id = await _vendorId();
    return id == null || id.trim().isEmpty ? _uuid.v4() : id;
  }
}
