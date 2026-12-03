import 'dart:convert';

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/models/http_response.dart';

/// Битва по HTTP (gateway): вход в бой, свойства битвы, бот и выход из очереди.
class BattleClient {
  final AuthorizedHttpClient authorizedHttpClient;

  BattleClient(this.authorizedHttpClient);

  /// Вход в бой и heartbeat очереди: битва, в которой игрок активен, иначе
  /// очередь matchmaking (поставить, подтвердить или принять в идущую битву).
  Future<BattleProperties?> init([String? battleId]) async {
    final response = await authorizedHttpClient.post(
      '/battle/init',
      body: {if (battleId != null) 'battleId': battleId},
    );

    return _properties(response);
  }

  Future<BattleProperties?> getProperties(String battleId) async {
    final response = await authorizedHttpClient.get('/battle/getProperties', query: {'battleId': battleId});

    return _properties(response);
  }

  Future<void> connectBot(String battleId) async {
    await authorizedHttpClient.post('/battle/connectBot', body: {'battleId': battleId});
  }

  /// Выход из очереди или из битвы, куда игрок принят, но ещё не подключился.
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
