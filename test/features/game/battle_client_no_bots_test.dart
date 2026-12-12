import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';

class _CapturingClient implements AuthorizedHttpClient {
  final List<Object?> bodies = [];

  @override
  Future<HttpResponse> post(String path, {Object? body}) async {
    bodies.add(body);
    return const HttpResponse(statusCode: 200, body: '{}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('BattleClient.init: кнопка «без ботов» (TASK-21)', () {
    test('первый запрос без битвы — noBots в теле', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, true);

      expect(http.bodies.single, {'noBots': true});
    });

    test('опрос с battleId — noBots не уходит', () async {
      final http = _CapturingClient();

      await BattleClient(http).init('b1', true);

      expect(http.bodies.single, {'battleId': 'b1'});
    });

    test('тренировка (TASK-2): training только в первом запросе', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, false, true);
      await BattleClient(http).init('b1', false, true);

      expect(http.bodies, [
        {'training': true},
        {'battleId': 'b1'},
      ]);
    });

    test('обычный Play — без noBots', () async {
      final http = _CapturingClient();

      await BattleClient(http).init();

      expect(http.bodies.single, <String, Object>{});
    });
  });
}
