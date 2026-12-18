import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/websocket/config/streaming_config.dart';

String http(String value) {
  dotenv.loadFromString(envString: 'GATEWAY_HTTP_ADDRESS=$value');
  return HttpConfig.fromEnv().origin;
}

String ws(String value) {
  dotenv.loadFromString(envString: 'STREAMING_WS_ADDRESS=$value');
  return StreamingConfig.fromEnv().origin;
}

/// Схема адресов gateway и streaming из .env (env/.env.dev|uat|prod).
void main() {
  test('адреса стендов dev/uat/prod: https и wss без порта', () {
    expect(http('https://dodgepoint.beartrando.org'), 'https://dodgepoint.beartrando.org');
    expect(ws('wss://dodgepoint-streaming.beartrando.org'), 'wss://dodgepoint-streaming.beartrando.org');
  });

  test('схема из адреса сохраняется; стандартный порт убирается, нестандартный остаётся', () {
    expect(http('http://192.168.31.175:9090'), 'http://192.168.31.175:9090');
    expect(http('https://dodgepoint.beartrando.org:443/'), 'https://dodgepoint.beartrando.org');
    expect(ws('ws://192.168.31.175:8080'), 'ws://192.168.31.175:8080');
    expect(ws('https://dodgepoint-streaming.beartrando.org'), 'wss://dodgepoint-streaming.beartrando.org');
  });

  test('без схемы: HTTP — https, WebSocket — wss (localhost — ws)', () {
    expect(http('dodgepoint.beartrando.org'), 'https://dodgepoint.beartrando.org');
    expect(ws('dodgepoint-streaming.beartrando.org'), 'wss://dodgepoint-streaming.beartrando.org');
    expect(ws('localhost:8080'), 'ws://localhost:8080');
    expect(http('localhost:9090'), 'https://localhost:9090');
  });
}
