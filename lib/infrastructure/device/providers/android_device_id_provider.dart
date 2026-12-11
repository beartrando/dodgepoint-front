import 'package:uuid/uuid.dart';

import 'device_id_provider.dart';

/// Android: случайный UUID, сохраняется [DeviceService] в secure storage.
///
/// Раньше здесь был `androidInfo.id` — это `Build.ID`, номер сборки прошивки,
/// одинаковый у всех телефонов на ней, из-за чего разные устройства попадали
/// в один аккаунт (TASK-1).
class AndroidDeviceIdProvider implements DeviceIdProvider {
  final Uuid _uuid;

  AndroidDeviceIdProvider({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  @override
  Future<String> getDeviceId() async => _uuid.v4();
}
