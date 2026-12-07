import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/domain/battle_state.dart';

/// Свойства битвы (gateway): состав, статус, карта. Меняются редко, в отличие от
/// снимков арены (BattleObject), которые идут по streaming.
class BattleProperties {
  final String id;
  final BattleStatus status;
  final List<String> playerIds;

  /// Боты, когда-либо входившие в битву.
  final List<String> botIds;

  /// 0 — карты ещё нет: битва не дошла до engine.
  final double mapWidth;
  final double mapHeight;

  /// Рейтинг битвы (DODGEPOINT-19): строки участников, которые сейчас в бою.
  final List<BattleRatingRow> rating;

  const BattleProperties({
    required this.id,
    required this.status,
    required this.playerIds,
    this.botIds = const [],
    required this.mapWidth,
    required this.mapHeight,
    this.rating = const [],
  });

  bool get hasMap => mapWidth > 0 && mapHeight > 0;

  /// Битва в очереди: ждёт соперников, можно позвать бота.
  bool get isQueued => status == BattleStatus.created;

  /// Битва сформирована — к ней можно подключаться по streaming (BattleStart).
  bool get isFormed =>
      status == BattleStatus.matched || status == BattleStatus.ready || status == BattleStatus.started;

  bool get isTerminal =>
      status == BattleStatus.finished || status == BattleStatus.cancelled || status == BattleStatus.timeout;
}
