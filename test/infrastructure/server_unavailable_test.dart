import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/auth/api/auth_client.dart';
import 'package:front/infrastructure/auth/auth_service.dart';
import 'package:front/infrastructure/auth/token_storage.dart';
import 'package:front/infrastructure/auth/value_objects/access_token.dart';
import 'package:front/infrastructure/auth/value_objects/refresh_token.dart';
import 'package:front/infrastructure/device/device_service.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/http/exceptions/server_unavailable_exception.dart';
import 'package:front/infrastructure/websocket/config/websocket_config.dart';
import 'package:front/infrastructure/websocket/websocket_connection.dart';

class _Config implements WebsocketConfig {
  @override
  final String origin;
  _Config(this.origin);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Socket extends WebsocketConnection<String> {
  _Socket(super.config, super.accessToken);

  @override
  int get heartbeatTimer => 1;

  @override
  Duration get silenceLimit => const Duration(seconds: 2);

  @override
  void messageHandler(List<int> message) => safeAdd(String.fromCharCodes(message));
}

class _Tokens implements TokenStorage {
  int deleted = 0;

  @override
  Future<AccessToken?> readAccessToken() async => AccessToken('a');
  @override
  Future<RefreshToken?> readRefreshToken() async => RefreshToken('r');
  @override
  Future<void> deleteAccessToken() async => deleted++;
  @override
  Future<void> deleteRefreshToken() async => deleted++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Device implements DeviceService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Сервер выключен (TASK-196): настоящий сервер на этой же машине.
void main() {
  test('порт закрыт, прокси отвечает 502, сервер молчит — ServerUnavailableException', () async {
    var code = 502;
    final server = await HttpServer.bind('127.0.0.1', 0);
    server.listen((request) {
      if (code == 0) return; // Молчит.
      request.response
        ..statusCode = code
        ..close();
    });
    var reported = 0;
    HttpClient client(int port) => HttpClient(
      HttpConfig(origin: 'http://127.0.0.1:$port'),
      timeout: const Duration(milliseconds: 300),
      onUnavailable: () => reported++,
    );
    final up = client(server.port);

    await expectLater(up.get('/x'), throwsA(isA<ServerUnavailableException>()));
    code = 0;
    await expectLater(up.post('/x'), throwsA(isA<ServerUnavailableException>()));
    code = 404;
    expect((await up.get('/x')).statusCode, 404);
    await server.close(force: true);
    await expectLater(up.get('/x'), throwsA(isA<ServerUnavailableException>()));
    expect(reported, 3);
  });

  test('сервер недоступен — токены не стираются', () async {
    final tokens = _Tokens();
    final auth = AuthService(AuthClient(HttpClient(const HttpConfig(origin: 'http://127.0.0.1:1'))), tokens, _Device());

    await expectLater(auth.ensureAccessToken(), throwsA(isA<ServerUnavailableException>()));
    expect(tokens.deleted, 0);
  });

  test('соединение: сервер замолчал — потеряно; переподключение отдаёт сообщения в тот же поток', () async {
    final sockets = <WebSocket>[];
    final server = await HttpServer.bind('127.0.0.1', 0);
    server.listen((request) async => sockets.add(await WebSocketTransformer.upgrade(request)..listen((_) {})));

    final connection = _Socket(_Config('ws://127.0.0.1:${server.port}'), AccessToken('a'));
    final messages = <String>[];
    var lost = Completer<void>();
    connection.messages.listen(messages.add);
    connection.onConnectionLost = () => lost.complete();
    await connection.ready;

    sockets.single.add([49]);
    await lost.future.timeout(const Duration(seconds: 5));
    expect(connection.isConnected, isFalse);

    lost = Completer<void>();
    await connection.reconnect();
    while (sockets.length < 2) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    sockets.last.add([50]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(messages, ['1', '2']);

    // Сервер выключился: обрыв замечен, подключиться нельзя, но можно пробовать ещё.
    await server.close(force: true);
    await sockets.last.close();
    await lost.future.timeout(const Duration(seconds: 5));
    await expectLater(connection.reconnect(), throwsA(anything));
    await expectLater(connection.reconnect(), throwsA(anything));
    await connection.close();
  });
}
