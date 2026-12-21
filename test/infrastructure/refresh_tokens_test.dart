import 'package:flutter_test/flutter_test.dart';
import 'package:front/infrastructure/auth/api/auth_client.dart';
import 'package:front/infrastructure/auth/value_objects/refresh_token.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/http/models/http_response.dart';

class _Http extends HttpClient {
  _Http(this.reply) : super(const HttpConfig(origin: 'http://x'));
  final HttpResponse reply;
  Object? sent;

  @override
  Future<HttpResponse> post(String path, {Map<String, String>? headers, Object? body}) async {
    sent = body;
    return reply;
  }
}

/// Обновление токена (TASK-101).
void main() {
  test('токен уходит в поле token, как в контракте', () async {
    final http = _Http(
      HttpResponse(statusCode: 200, body: '{"session":{"accessToken":"a","refreshToken":"r2"}}', headers: const {}),
    );
    final session = await AuthClient(http).refreshTokens(RefreshToken('r1'));

    expect(http.sent, {'token': 'r1'});
    expect(session.refreshToken.value, 'r2');
  });

  test('401 с ошибкой в теле — исключение', () {
    final http = _Http(
      HttpResponse(statusCode: 401, body: '{"error":{"code":1,"details":"Invalid session"}}', headers: const {}),
    );

    expect(AuthClient(http).refreshTokens(RefreshToken('r1')), throwsA(anything));
  });
}
