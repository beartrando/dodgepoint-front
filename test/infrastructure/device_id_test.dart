import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/auth/api/auth_client.dart';
import 'package:front/infrastructure/auth/auth_service.dart';
import 'package:front/infrastructure/auth/token_storage.dart';
import 'package:front/infrastructure/auth/value_objects/access_token.dart';
import 'package:front/infrastructure/auth/value_objects/refresh_token.dart';
import 'package:front/infrastructure/auth/value_objects/session_object.dart';
import 'package:front/infrastructure/device/device_service.dart';
import 'package:front/infrastructure/device/providers/android_device_id_provider.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/device/providers/ios_device_id_provider.dart';
import 'package:front/infrastructure/device/value_objects/device_id.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/infrastructure/storage/secure_storage.dart';

/// secure storage в памяти; [data] — «одно устройство» для нескольких экземпляров.
class MemoryStorage extends SecureStorage {
  MemoryStorage([Map<String, String>? shared]) : data = shared ?? {};
  final Map<String, String> data;

  @override
  Future<void> save(String key, String value) async => data[key] = value;
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<void> deleteAll() async => data.clear();
}

class MemoryTokenStorage extends TokenStorage {
  final Map<String, String> data = {};
  @override
  Future<void> save(String key, String value) async => data[key] = value;
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> delete(String key) async => data.remove(key);
}

String uuidN(int n) =>
    '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

/// Провайдер, который на каждый вызов отдаёт новый UUID и отвечает с задержкой.
class CountingProvider implements DeviceIdProvider {
  int calls = 0;
  @override
  Future<String> getDeviceId() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return uuidN(calls);
  }
}

class FixedProvider implements DeviceIdProvider {
  FixedProvider(this.id);
  final String id;
  @override
  Future<String> getDeviceId() async => id;
}

class FakeAuthClient extends AuthClient {
  FakeAuthClient() : super(HttpClient(const HttpConfig(origin: 'http://x')));
  final calls = <DeviceId>[];

  @override
  Future<SessionObject> anonymousSignIn(DeviceId deviceId) async {
    calls.add(deviceId);
    return const SessionObject(
      accessToken: AccessToken('a'),
      refreshToken: RefreshToken('r'),
    );
  }
}

class CapturingHttpClient extends HttpClient {
  CapturingHttpClient() : super(const HttpConfig(origin: 'http://x'));
  Object? body;
  @override
  Future<HttpResponse> post(
    String path, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    this.body = body;
    throw StateError('captured');
  }
}

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  setUp(DeviceService.resetForTest);

  group('провайдеры ID устройства (TASK-1)', () {
    test('Android: случайный UUID v4, разный на разных устройствах', () async {
      final a = await AndroidDeviceIdProvider().getDeviceId();
      final b = await AndroidDeviceIdProvider().getDeviceId();
      expect(a, matches(_uuidV4));
      expect(b, matches(_uuidV4));
      expect(a, isNot(b));
    });

    test('iOS: identifierForVendor, если есть', () async {
      final id = await IosDeviceIdProvider(
        vendorId: () async => 'E621E1F8-C36C-495A-93FC-0C247A3E6E5F',
      ).getDeviceId();
      expect(id, 'E621E1F8-C36C-495A-93FC-0C247A3E6E5F');
    });

    test(
      'iOS: identifierForVendor = null или пусто → UUID, не пустая строка',
      () async {
        for (final vendor in [null, '', '  ']) {
          final id = await IosDeviceIdProvider(
            vendorId: () async => vendor,
          ).getDeviceId();
          expect(id, matches(_uuidV4), reason: 'vendor=$vendor');
        }
      },
    );
  });

  group('DeviceService', () {
    test(
      'ID создаётся один раз и сохраняется: перезапуск — тот же ID',
      () async {
        final storage = <String, String>{};
        final provider = CountingProvider();
        final first = await DeviceService(
          deviceIdProvider: provider,
          storage: MemoryStorage(storage),
        ).getDeviceId();
        final again = await DeviceService(
          deviceIdProvider: provider,
          storage: MemoryStorage(storage),
        ).getDeviceId();

        expect(first, again);
        expect(provider.calls, 1);
        expect(storage[DeviceService.deviceIdKey], first.value);
      },
    );

    test('одновременные запросы из двух экземпляров дают один ID', () async {
      final storage = <String, String>{};
      final provider = CountingProvider();
      final ids = await Future.wait([
        DeviceService(
          deviceIdProvider: provider,
          storage: MemoryStorage(storage),
        ).getDeviceId(),
        DeviceService(
          deviceIdProvider: provider,
          storage: MemoryStorage(storage),
        ).getDeviceId(),
      ]);

      expect(ids[0], ids[1]);
      expect(provider.calls, 1);
    });

    test(
      'сохранённый номер прошивки заменяется новым UUID (без переноса)',
      () async {
        final storage = {DeviceService.deviceIdKey: 'TP1A.220624.014'};

        final id = await DeviceService(
          deviceIdProvider: CountingProvider(),
          storage: MemoryStorage(storage),
        ).getDeviceId();

        expect(id.value, uuidN(1));
        expect(storage[DeviceService.deviceIdKey], uuidN(1));
      },
    );

    test('сохранённый UUID с iOS/web остаётся (аккаунт тот же)', () async {
      const ios = 'E621E1F8-C36C-495A-93FC-0C247A3E6E5F';
      final provider = CountingProvider();

      final id = await DeviceService(
        deviceIdProvider: provider,
        storage: MemoryStorage({DeviceService.deviceIdKey: ios}),
      ).getDeviceId();

      expect(id.value, ios);
      expect(provider.calls, 0);
    });

    test('пустой или не-UUID ID от провайдера не сохраняется', () async {
      for (final bad in ['', ' ', 'TP1A.220624.014']) {
        final storage = <String, String>{};
        await expectLater(
          DeviceService(
            deviceIdProvider: FixedProvider(bad),
            storage: MemoryStorage(storage),
          ).getDeviceId(),
          throwsStateError,
          reason: bad,
        );
        expect(storage, isEmpty);
      }
    });
  });

  test('AuthService: анонимный вход отправляет сохранённый UUID', () async {
    final client = FakeAuthClient();
    final auth = AuthService(
      client,
      MemoryTokenStorage(),
      DeviceService(
        deviceIdProvider: CountingProvider(),
        storage: MemoryStorage({DeviceService.deviceIdKey: 'TP1A.220624.014'}),
      ),
    );

    await auth.getOrCreateAccessToken(true);
    await auth.getOrCreateAccessToken(true);

    expect(client.calls.map((d) => d.value), [uuidN(1), uuidN(1)]);
  });

  test('AuthClient: в теле только deviceId', () async {
    final http = CapturingHttpClient();

    await expectLater(
      AuthClient(http).anonymousSignIn(DeviceId(uuidN(7))),
      throwsStateError,
    );
    expect(http.body, {'deviceId': uuidN(7)});
  });
}
