import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/app_game.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/infrastructure/visit/visit_reporter.dart';

class _Http implements AuthorizedHttpClient {
  final sent = <Object?>[];
  int status = 200;

  @override
  Future<HttpResponse> post(String path, {Object? body}) async {
    sent.add((path, body.toString()));
    return HttpResponse(statusCode: status);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const device = MethodChannel('dodgepoint/device');
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(device, null));

  test('TASK-268: запуск — раз в день, не дошёл — ещё раз при следующем открытии', () async {
    final http = _Http()..status = 503;
    var now = DateTime.utc(2026, 12, 28, 23, 50);
    final visits = VisitReporter(http, game: AppGame.spinSword, now: () => now);

    await visits.report();
    http.status = 200;
    await visits.report();
    await visits.report();
    expect(http.sent, List.filled(2, ('/battle/visit', '{game: GAME_SPIN_SWORD}')));

    now = DateTime.utc(2026, 12, 29, 0, 5);
    await visits.report();
    expect(http.sent, hasLength(3));
  });

  test('TASK-268: робот Google Play называет себя', () async {
    messenger.setMockMethodCallHandler(device, (call) async => call.method == 'isTestLab');
    final http = _Http();

    await VisitReporter(http, game: AppGame.dodgepoint).report();
    expect(http.sent, [('/battle/visit', '{game: GAME_DODGEPOINT, robot: true}')]);
  });
}
