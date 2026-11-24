import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Последний снимок битвы и «я» — источник данных для рендера и HUD.
class BattleView extends ValueNotifier<BattleState?> {
  final String myId;

  BattleView(this.myId) : super(null);

  /// На сколько секунд экстраполировать объекты между снимками (не больше срока снимка).
  static const double maxExtrapolation = 0.1;

  BattleParticipant? get me => value?.participant(myId);

  BattleParticipant? get target {
    final targetId = me?.targetId;
    return targetId == null ? null : value?.participant(targetId);
  }

  /// Визуальная позиция между снимками: позиция + скорость × прошедшее время.
  /// Только для плавности отображения — состояние мира клиент не меняет.
  Vec2 extrapolate(Vec2 position, Vec2 velocity, DateTime now) {
    final state = value;
    if (state == null) return position;
    final age = now.difference(state.receivedAt).inMicroseconds / 1e6;
    return position + velocity * age.clamp(0.0, maxExtrapolation);
  }
}
