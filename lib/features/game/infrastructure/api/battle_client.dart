import 'dart:convert';

import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/contracts/proto/matchmaking.pb.dart' as matchmaking_proto;
import 'package:front/features/game/domain/battle_list_item.dart';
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
  /// [create] — создать свой бой (TASK-100), тоже только в первом запросе;
  /// [rejoin] — войти в битву [battleId], даже если игрок раньше из неё вышел.
  /// Игра сборки (TASK-60) уходит всегда: битвы разных игр не смешиваются.
  Future<BattleProperties?> init([String? battleId, bool noBots = false, bool training = false, bool create = false, bool rejoin = false]) async {
    final response = await authorizedHttpClient.post(
      '/battle/init',
      body: {
        'game': game.wire,
        if (battleId != null) 'battleId': battleId,
        if (battleId == null && noBots) 'noBots': true,
        if (battleId == null && training) 'training': true,
        if (battleId == null && create) 'create': true,
        if (battleId != null && rejoin) 'rejoin': true,
      },
    );

    return _properties(response);
  }

  /// Активные бои игры (TASK-100): публичные или, отдельно, приватные; идёт ли выкладка (TASK-156).
  Future<BattleList> list({bool private = false}) async {
    final response = await authorizedHttpClient.get('/battle/list', query: {
      'game': game.wire,
      if (private) 'private': '1',
    });
    final proto = matchmaking_proto.BattleListResponse()
      ..mergeFromProto3Json(jsonDecode(response.body ?? '{}'), ignoreUnknownFields: true);

    return BattleList(maintenance: proto.maintenance, [
      for (final item in proto.items)
        BattleListItem(
          id: item.battleId,
          arena: switch (item.arena) {
            battle_proto.Arena.ARENA_COLUMN => ArenaKind.column,
            battle_proto.Arena.ARENA_COLUMNS => ArenaKind.columns,
            _ => ArenaKind.open,
          },
          players: item.players,
          bots: item.bots,
          size: item.size,
          noBots: item.noBots,
          teams: item.teams,
          createdAt: item.hasCreatedAt() ? item.createdAt.toDateTime() : null,
        ),
    ]);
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
