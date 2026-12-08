import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_rating.dart';

/// Рейтинг текущей битвы (DODGEPOINT-19): опрашивает свойства битвы раз в
/// [interval] (engine публикует их раз в секунду) и держит отсортированные строки
/// в [rating]. Битва завершилась — последний рейтинг остаётся, опрос прекращается.
/// Ошибка запроса не мешает игре: остаётся прежний рейтинг.
///
/// Свой результат виден и после выбывания: engine присылает только тех, кто в
/// бою, поэтому пропавшая своя строка ([myId]) остаётся с последним счётом,
/// отмеченная [BattleRatingRow.out], на своём месте по сортировке.
class BattleRatingPoller {
  final Future<BattleProperties?> Function(String battleId) getProperties;
  final Duration interval;
  final String? myId;

  /// Последняя своя строка от engine в текущей битве.
  BattleRatingRow? _mine;

  final ValueNotifier<List<BattleRatingRow>> rating = ValueNotifier(const []);

  Timer? _timer;
  String? _battleId;

  /// Битва, по которой сейчас идёт запрос: ответ по старой битве не мешает
  /// первому опросу новой.
  String? _inFlightFor;

  BattleRatingPoller({required this.getProperties, this.interval = const Duration(seconds: 1), this.myId});

  String? get battleId => _battleId;

  /// Следить за битвой [battleId]; новая битва — рейтинг с нуля.
  void watch(String battleId) {
    if (_battleId == battleId) return;

    _timer?.cancel();
    _battleId = battleId;
    _mine = null;
    rating.value = const [];
    unawaited(refresh());
    _timer = Timer.periodic(interval, (_) => unawaited(refresh()));
  }

  Future<void> refresh() async {
    final battleId = _battleId;
    if (battleId == null || _inFlightFor == battleId) return;

    _inFlightFor = battleId;
    try {
      final properties = await getProperties(battleId);
      if (battleId != _battleId || properties == null) return;

      rating.value = List.unmodifiable(BattleRatingRow.sorted(_withMine(properties.rating)));

      if (properties.isTerminal) {
        _timer?.cancel();
        _timer = null;
      }
    } catch (_) {
      // Сеть или сервер: показываем прежний рейтинг до следующего опроса.
    } finally {
      if (_inFlightFor == battleId) _inFlightFor = null;
    }
  }

  List<BattleRatingRow> _withMine(List<BattleRatingRow> rows) {
    final mine = rows.where((r) => r.profileId == myId).firstOrNull;
    if (mine != null) {
      _mine = mine;
      return rows;
    }
    final last = _mine;
    return last == null ? rows : [...rows, last.asOut()];
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _battleId = null;
    rating.dispose();
  }
}
