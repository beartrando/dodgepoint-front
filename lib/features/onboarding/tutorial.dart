import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Подсказки обучения по порядку (TASK-224).
enum TutorialStep { move, loot, kinds, colors, upgrade, victory }

/// Обучение в тренировке (TASK-224): «двигайся» и «собирай» уходят, когда игрок это сделал,
/// остальные — через [reading]. После последней обучение заканчивается, тренировка идёт дальше.
class Tutorial extends ValueNotifier<TutorialStep?> {
  static const reading = Duration(seconds: 8);

  /// Насколько отойти, ед. арены.
  static const distance = 100.0;

  Tutorial() : super(null);

  Vec2? _from;
  int _items = 0;
  DateTime? _since;

  void start() => _show(TutorialStep.move);

  void skip() => _show(null);

  void observe(BattleParticipant me, DateTime now) {
    final step = value;
    if (step == null) return;

    // С чего началась подсказка.
    if (_since == null) {
      _since = now;
      _from = me.position;
      _items = me.itemCount;
    }
    // Мечи сломались — считаем с того, что осталось.
    if (me.itemCount < _items) _items = me.itemCount;

    final done = switch (step) {
      TutorialStep.move => (me.position - _from!).length >= distance,
      TutorialStep.loot => me.itemCount > _items,
      _ => now.difference(_since!) >= reading,
    };

    if (done) _show(step == TutorialStep.values.last ? null : TutorialStep.values[step.index + 1]);
  }

  void _show(TutorialStep? step) {
    _since = null;
    value = step;
  }
}
