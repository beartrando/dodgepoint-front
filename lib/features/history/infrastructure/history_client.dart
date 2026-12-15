import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/history/domain/battle_history.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/http/providers/authorized_http_client_provider.dart';
import 'package:front/infrastructure/proto/converters/timestamp_converter.dart';
import 'package:front/app_game.dart';

/// История боёв, детали боя и статистика игрока по HTTP (gateway, TASK-59).
class HistoryClient {
  static const pageSize = 20;
  static const _timestamp = TimestampConverter();

  final AuthorizedHttpClient http;

  /// История и статистика — по игре сборки (TASK-60).
  final AppGame game;

  HistoryClient(this.http, {AppGame? game}) : game = game ?? appGame;

  Future<BattleHistoryPage> history({DateTime? before}) async {
    final response = await http.get(
      '/battle/history',
      query: {
        'limit': '$pageSize',
      'game': game.wire,
        if (before != null) 'before': before.toUtc().toIso8601String(),
      },
    );
    return parseHistory(response.body);
  }

  Future<BattleDetails?> details(String battleId) async {
    final response = await http.get(
      '/battle/details',
      query: {'battleId': battleId},
    );
    return parseDetails(response.body);
  }

  Future<PlayerStats> stats() async {
    final response = await http.get('/battle/stats', query: {'game': game.wire});
    return parseStats(response.body);
  }

  static T _parse<T extends Object>(String? body, T message) {
    if (body != null && body.isNotEmpty) {
      (message as dynamic).mergeFromProto3Json(
        jsonDecode(body),
        ignoreUnknownFields: true,
      );
    }
    return message;
  }

  static BattleHistoryPage parseHistory(String? body) {
    final proto = _parse(body, battle_proto.BattleHistoryResponse());
    if (proto.hasError()) throw proto.error;
    final history = proto.history;
    return BattleHistoryPage([
      for (final i in history.items)
        BattleHistoryEntry(
          battleId: i.battleId,
          startedAt: _timestamp.from(i.startedAt),
          duration: Duration(seconds: i.durationSeconds),
          participants: i.participants,
          exitReason: exitReason(i.exitReason),
          hitsDealt: i.hitsDealt,
          hitsTaken: i.hitsTaken,
          eliminations: i.eliminations,
        ),
    ], history.hasNextBefore() ? _timestamp.from(history.nextBefore) : null);
  }

  static BattleDetails? parseDetails(String? body) {
    final proto = _parse(body, battle_proto.BattleDetailsResponse());
    if (proto.hasError()) throw proto.error;
    if (!proto.hasDetails()) return null;
    final d = proto.details;
    return BattleDetails(
      battleId: d.battleId,
      startedAt: _timestamp.from(d.startedAt),
      finishedAt: d.hasFinishedAt() ? _timestamp.from(d.finishedAt) : null,
      participants: [
        for (final p in d.participants)
          BattleDetailsParticipant(
            profileId: p.profileId,
            hitsDealt: p.hitsDealt,
            hitsTaken: p.hitsTaken,
            eliminations: p.eliminations,
            exitReason: exitReason(p.exitReason),
          ),
      ],
    );
  }

  static PlayerStats parseStats(String? body) {
    final proto = _parse(body, battle_proto.BattleStatsResponse());
    if (proto.hasError()) throw proto.error;
    final s = proto.stats;
    return PlayerStats(
      battles: s.battles,
      survived: s.survived,
      eliminations: s.eliminations,
      hitsDealt: s.hitsDealt,
      hitsTaken: s.hitsTaken,
      bestEliminations: s.bestEliminations,
      bestBattleId: s.bestBattleId,
    );
  }

  static ExitReason exitReason(battle_proto.ParticipantExitReason reason) =>
      switch (reason) {
        battle_proto.ParticipantExitReason.EXIT_ELIMINATED =>
          ExitReason.eliminated,
        battle_proto.ParticipantExitReason.EXIT_LEFT => ExitReason.left,
        battle_proto.ParticipantExitReason.EXIT_DISCONNECTED =>
          ExitReason.disconnected,
        battle_proto.ParticipantExitReason.EXIT_IDLE => ExitReason.idle,
        battle_proto.ParticipantExitReason.EXIT_NOT_STARTED =>
          ExitReason.notStarted,
        battle_proto.ParticipantExitReason.EXIT_BATTLE_FINISHED =>
          ExitReason.battleFinished,
        _ => ExitReason.inBattle,
      };
}

final historyClientProvider = Provider<HistoryClient>(
  (ref) => HistoryClient(ref.watch(authorizedHttpClientProvider)),
);

/// Статистика игрока (TASK-59); обновляется при каждом открытии профиля.
final playerStatsProvider = FutureProvider.autoDispose<PlayerStats>(
  (ref) => ref.watch(historyClientProvider).stats(),
);
