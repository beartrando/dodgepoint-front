import 'dart:convert';

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';
import 'package:front/app_game.dart';

/// Битва по HTTP (gateway): вход в бой, свойства битвы, бот и выход из очереди.
class BattleClient {
  final AuthorizedHttpClient authorizedHttpClient;
  final AppGame game;

  BattleClient(this.authorizedHttpClient, {AppGame? game}) : game = game ?? appGame;

  /// Вход в бой и heartbeat очереди: битва, в которой игрок активен, иначе
  /// очередь matchmaking (поставить, подтвердить или принять в идущую битву).
  /// [noBots] — кнопка «без ботов» (TASK-21): новая битва, куда боты не заходят;
  /// [training] — тренировка (TASK-2): личная битва с ботами, которые не стреляют.
  /// Оба флага уходят только с первым запросом, пока битвы ещё нет.
  /// Игра сборки (TASK-60) уходит всегда: битвы разных игр не смешиваются.
  Future<BattleProperties?> init([String? battleId, bool noBots = false, bool training = false]) async {
    final response = await authorizedHttpClient.post(
      '/battle/init',
      body: {
        'game': game.wire,
        if (battleId != null) 'battleId': battleId,
        if (battleId == null && noBots) 'noBots': true,
        if (battleId == null && training) 'training': true,
      },
    );

    return _properties(response);
  }

  Future<BattleProperties?> getProperties(String battleId) async {
    final response = await authorizedHttpClient.get('/battle/getProperties', query: {'battleId': battleId});

    return _properties(response);
  }

  /// Явный выход из битвы на любой стадии (TASK-19).
  Future<void> leave(String battleId) async {
    await authorizedHttpClient.post('/battle/leave', body: {'battleId': battleId});
  }

  static BattleProperties? _properties(HttpResponse response) => parseProperties(response.body);

  static BattleProperties? parseProperties(String? body) {
    if (body == null || body.isEmpty) return null;

    final proto = battle_proto.BattlePropertiesResponse()
      ..mergeFromProto3Json(jsonDecode(body), ignoreUnknownFields: true);

    if (proto.hasError()) throw proto.error;

    return proto.hasProperties() ? BattleConverter.propertiesFromProto(proto.properties) : null;
  }
}
