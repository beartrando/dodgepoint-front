import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/battle_rating.dart';

/// Рейтинг текущей битвы (DODGEPOINT-19, TASK-237): спрашивает его раз в [interval]
/// (engine публикует счёт раз в секунду) и держит строки в [rating] — по местам, как их
/// раздал сервер. Битва завершилась — последний рейтинг остаётся, опрос прекращается.
/// Ошибка запроса не мешает игре: остаётся прежний рейтинг.
///
/// Свой результат виден и после выбывания: engine присылает только тех, кто в
/// бою, поэтому пропавшая своя строка ([myId]) остаётся с последним счётом,
/// отмеченная [BattleRatingRow.out], в конце.
class BattleRatingPoller {
  final Future<BattleRating?> Function(String battleId) getRating;
  final Duration interval;
  final String? myId;

  /// Последняя своя строка от engine в текущей битве.
  BattleRatingRow? _mine;

  /// Рейтинг показывается на столько позже: у наблюдателя бой отстаёт, и счёт не должен
  /// опережать картинку и выдавать исход (TASK-255).
  Duration delay = Duration.zero;

  /// Полученное, но ещё не показанное: когда получено и что.
  final Queue<(DateTime, BattleRating)> _pending = Queue();

  /// Итог получен: спрашивать больше нечего, остаётся показать.
  bool _finalReceived = false;

  final ValueNotifier<List<BattleRatingRow>> rating = ValueNotifier(const []);

  Timer? _timer;
  String? _battleId;

  /// Битва, по которой сейчас идёт запрос: ответ по старой битве не мешает
  /// первому опросу новой.
  String? _inFlightFor;

  final DateTime Function() now;

  BattleRatingPoller({
    required this.getRating,
    this.interval = const Duration(seconds: 1),
    this.myId,
    this.now = DateTime.now,
  });

  String? get battleId => _battleId;

  /// Следить за битвой [battleId]; новая битва — рейтинг с нуля.
  void watch(String battleId) {
    if (_battleId == battleId) return;

    _timer?.cancel();
    _battleId = battleId;
    _mine = null;
    _pending.clear();
    _finalReceived = false;
    rating.value = const [];
    unawaited(refresh());
    _timer = Timer.periodic(interval, (_) => unawaited(refresh()));
  }

  Future<void> refresh() async {
    final battleId = _battleId;
    _show();
    if (battleId == null || _inFlightFor == battleId || _finalReceived) return;

    _inFlightFor = battleId;
    try {
      final answer = await getRating(battleId);
      if (battleId != _battleId || answer == null) return;

      _finalReceived = answer.isFinal;
      _pending.add((now(), answer));
      _show();
    } catch (_) {
      // Сеть или сервер: показываем прежний рейтинг до следующего опроса.
    } finally {
      if (_inFlightFor == battleId) _inFlightFor = null;
    }
  }

  /// Показать то, чьё время пришло.
  void _show() {
    final until = now().subtract(delay);

    while (_pending.isNotEmpty && !_pending.first.$1.isAfter(until)) {
      final (_, answer) = _pending.removeFirst();
      rating.value = List.unmodifiable(_withMine(answer.rows));

      if (answer.isFinal) {
        _timer?.cancel();
        _timer = null;
      }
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
