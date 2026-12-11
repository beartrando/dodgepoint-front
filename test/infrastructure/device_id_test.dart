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

/// secure storage в памяти; [shared] — «одно устройство» для нескольких экземпляров.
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

/// Провайдер, который на каждый вызов отдаёт новый ID и отвечает с задержкой.
class CountingProvider implements DeviceIdProvider {
  int calls = 0;
  @override
  Future<String> getDeviceId() async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return 'uuid-$calls';
  }
}

class FakeAuthClient extends AuthClient {
  FakeAuthClient() : super(HttpClient(const HttpConfig(origin: 'http://x')));
  final calls = <(DeviceId, DeviceId?)>[];
  bool fail = false;

  @override
  Future<SessionObject> anonymousSignIn(
    DeviceId deviceId, {
    DeviceId? legacyDeviceId,
  }) async {
    calls.add((deviceId, legacyDeviceId));
    if (fail) throw Exception('network');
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

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  setUp(DeviceService.resetForTest);

  group('провайдеры ID устройства (TASK-1)', () {
    test('Android: случайный UUID v4, разный на разных устройствах', () async {
      final a = await AndroidDeviceIdProvider().getDeviceId();
      final b = await AndroidDeviceIdProvider().getDeviceId();
      expect(a, matches(_uuid));
      expect(b, matches(_uuid));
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
          expect(id, matches(_uuid), reason: 'vendor=$vendor');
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
        // «перезапуск»: новый экземпляр на том же хранилище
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
      'после обновления: старый ID (номер прошивки) не используется как текущий, '
      'но отдаётся как legacy',
      () async {
        final storage = {DeviceService.legacyDeviceIdKey: 'TP1A.220624.014'};
        final service = DeviceService(
          deviceIdProvider: CountingProvider(),
          storage: MemoryStorage(storage),
        );

        expect((await service.getDeviceId()).value, 'uuid-1');
        expect((await service.getLegacyDeviceId())?.value, 'TP1A.220624.014');

        await service.forgetLegacyDeviceId();
        expect(await service.getLegacyDeviceId(), isNull);
      },
    );

    test('пустой ID от провайдера не сохраняется', () async {
      final storage = <String, String>{};
      final service = DeviceService(
        deviceIdProvider: _EmptyProvider(),
        storage: MemoryStorage(storage),
      );
      await expectLater(service.getDeviceId(), throwsStateError);
      expect(storage, isEmpty);
    });
  });

  group('AuthService: анонимный вход с переносом', () {
    late Map<String, String> device;
    late FakeAuthClient client;
    late AuthService auth;

    setUp(() {
      device = {};
      client = FakeAuthClient();
      auth = AuthService(
        client,
        MemoryTokenStorage(),
        DeviceService(
          deviceIdProvider: CountingProvider(),
          storage: MemoryStorage(device),
        ),
      );
    });

    test('новая установка: только новый ID, без legacy', () async {
      await auth.getOrCreateAccessToken(true);

      expect(client.calls.single.$1.value, 'uuid-1');
      expect(client.calls.single.$2, isNull);
    });

    test(
      'обновление: старый ID отправляется один раз и удаляется после входа',
      () async {
        device[DeviceService.legacyDeviceIdKey] = 'TP1A.220624.014';

        await auth.getOrCreateAccessToken(true);
        await auth.getOrCreateAccessToken(true);

        expect(client.calls[0].$1.value, 'uuid-1');
        expect(client.calls[0].$2?.value, 'TP1A.220624.014');
        expect(client.calls[1].$1.value, 'uuid-1');
        expect(client.calls[1].$2, isNull);
        expect(device.containsKey(DeviceService.legacyDeviceIdKey), isFalse);
      },
    );

    test('вход не удался — старый ID остаётся до следующей попытки', () async {
      device[DeviceService.legacyDeviceIdKey] = 'TP1A.220624.014';
      client.fail = true;

      await expectLater(auth.getOrCreateAccessToken(true), throwsException);

      expect(device[DeviceService.legacyDeviceIdKey], 'TP1A.220624.014');
    });

    test('старый ID совпадает с текущим (iOS) — legacy не шлётся', () async {
      device[DeviceService.legacyDeviceIdKey] = 'same';
      device[DeviceService.deviceIdKey] = 'same';

      await auth.getOrCreateAccessToken(true);

      expect(client.calls.single.$2, isNull);
    });
  });

  test(
    'AuthClient кладёт legacyDeviceId в тело только когда он есть',
    () async {
      final http = CapturingHttpClient();
      final client = AuthClient(http);

      await expectLater(
        client.anonymousSignIn(
          const DeviceId('new'),
          legacyDeviceId: const DeviceId('old'),
        ),
        throwsStateError,
      );
      expect(http.body, {'deviceId': 'new', 'legacyDeviceId': 'old'});

      await expectLater(
        client.anonymousSignIn(const DeviceId('new')),
        throwsStateError,
      );
      expect(http.body, {'deviceId': 'new'});
    },
  );
}

class _EmptyProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => ' ';
}
