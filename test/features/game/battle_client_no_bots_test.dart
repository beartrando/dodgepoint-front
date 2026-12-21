import 'package:flutter_test/flutter_test.dart';
import 'package:front/app_game.dart';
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

      expect(http.bodies.single, {'game': 'GAME_DODGEPOINT', 'noBots': true});
    });

    test('опрос с battleId — noBots не уходит', () async {
      final http = _CapturingClient();

      await BattleClient(http).init('b1', true);

      expect(http.bodies.single, {'game': 'GAME_DODGEPOINT', 'battleId': 'b1'});
    });

    test('тренировка (TASK-2): training только в первом запросе', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, false, true);
      await BattleClient(http).init('b1', false, true);

      expect(http.bodies, [
        {'game': 'GAME_DODGEPOINT', 'training': true},
        {'game': 'GAME_DODGEPOINT', 'battleId': 'b1'},
      ]);
    });

    test('создать бой (TASK-100): create только в первом запросе; вход в выбранный — rejoin', () async {
      final http = _CapturingClient();

      await BattleClient(http).init(null, true, false, true);
      await BattleClient(http).init('b1', true, false, true);
      await BattleClient(http).init('b1', false, false, false, true);

      expect(http.bodies, [
        {'game': 'GAME_DODGEPOINT', 'noBots': true, 'create': true},
        {'game': 'GAME_DODGEPOINT', 'battleId': 'b1'},
        {'game': 'GAME_DODGEPOINT', 'battleId': 'b1', 'rejoin': true},
      ]);
    });

    test('обычный Play — без noBots', () async {
      final http = _CapturingClient();

      await BattleClient(http).init();

      expect(http.bodies.single, {'game': 'GAME_DODGEPOINT'});
    });
  });

  test('Spin Sword Arena (TASK-60): игра сборки уходит в каждом запросе входа', () async {
    final http = _CapturingClient();

    await BattleClient(http, game: AppGame.spinSword).init(null, false, true);

    expect(http.bodies.single, {'game': 'GAME_SPIN_SWORD', 'training': true});
  });

  test('игра сборки: по умолчанию Dodgepoint; spinswordarena — Spin Sword Arena', () {
    expect(appGame, AppGame.dodgepoint);
    expect(AppGame.parse('spinswordarena'), AppGame.spinSword);
    expect(AppGame.parse(''), AppGame.dodgepoint);
    expect(AppGame.spinSword.title, 'Spin Sword Arena');
  });
}
