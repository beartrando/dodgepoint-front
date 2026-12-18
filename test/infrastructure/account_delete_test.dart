import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/auth/api/auth_client.dart';
import 'package:front/infrastructure/auth/auth_service.dart';
import 'package:front/infrastructure/auth/token_storage.dart';
import 'package:front/infrastructure/auth/value_objects/access_token.dart';
import 'package:front/infrastructure/auth/value_objects/refresh_token.dart';
import 'package:front/infrastructure/auth/value_objects/session_object.dart';
import 'package:front/infrastructure/device/device_service.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/device/value_objects/device_id.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/storage/secure_storage.dart';

/// Удаление аккаунта на клиенте (TASK-74.15).

class _Storage extends SecureStorage {
  final Map<String, String> data = {};
  @override
  Future<void> save(String key, String value) async => data[key] = value;
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<void> deleteAll() async => data.clear();
}

class _Tokens extends TokenStorage {
  final Map<String, String> data = {};
  @override
  Future<void> save(String key, String value) async => data[key] = value;
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> delete(String key) async => data.remove(key);
}

class _NewIds implements DeviceIdProvider {
  int calls = 0;
  @override
  Future<String> getDeviceId() async => '00000000-0000-4000-8000-${(++calls).toString().padLeft(12, '0')}';
}

class _Client extends AuthClient {
  _Client() : super(HttpClient(const HttpConfig(origin: 'http://x')));
  final signIns = <DeviceId>[];
  final deletes = <AccessToken>[];
  Object? deleteError;

  @override
  Future<SessionObject> anonymousSignIn(DeviceId deviceId) async {
    signIns.add(deviceId);
    return SessionObject(
      accessToken: AccessToken('a${signIns.length}'),
      refreshToken: RefreshToken('r${signIns.length}'),
    );
  }

  @override
  Future<bool> verifyAccessToken(AccessToken accessToken) async => true;

  @override
  Future<bool> deleteAccount(AccessToken accessToken) async {
    if (deleteError != null) throw deleteError!;
    deletes.add(accessToken);
    return true;
  }
}

void main() {
  setUp(DeviceService.resetForTest);

  test('сервер удаляет аккаунт по токену; клиент забывает токены и ID устройства — новый вход с новым ID', () async {
    final client = _Client();
    final tokens = _Tokens();
    final storage = _Storage();
    final service = AuthService(client, tokens, DeviceService(deviceIdProvider: _NewIds(), storage: storage));

    await service.getOrCreateAccessToken();
    final before = client.signIns.single;

    await service.deleteAccount();

    expect(client.deletes.map((t) => t.value), ['a1']);
    expect(await tokens.readAccessToken(), isNull);
    expect(await tokens.readRefreshToken(), isNull);
    expect(storage.data[DeviceService.deviceIdKey], isNull);

    await service.getOrCreateAccessToken();
    expect(client.signIns, hasLength(2));
    expect(client.signIns.last, isNot(before));
  });

  test('ошибка сервера — токены и ID устройства остаются', () async {
    final client = _Client()..deleteError = Exception('Service unavailable');
    final tokens = _Tokens();
    final storage = _Storage();
    final service = AuthService(client, tokens, DeviceService(deviceIdProvider: _NewIds(), storage: storage));

    await service.getOrCreateAccessToken();

    await expectLater(service.deleteAccount(), throwsException);
    expect((await tokens.readAccessToken())?.value, 'a1');
    expect(storage.data[DeviceService.deviceIdKey], isNotNull);
  });
}
