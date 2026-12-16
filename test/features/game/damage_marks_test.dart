import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/damage_marks.dart';

BattleState _state(Map<String, int> lives) => BattleConverter.fromProto(battle_proto.BattleObject()
  ..id = 'b'
  ..participants.addAll([
    for (final e in lives.entries)
      battle_proto.BattleParticipant()
        ..profileId = e.key
        ..lives = e.value,
  ]));

/// Метки урона (TASK-66).
void main() {
  final t0 = DateTime(2026);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  test('убыль жизней — метка с числом снятых; рост и первый снимок — без меток', () {
    final marks = DamageMarks();

    marks.observe(_state({'a': 5, 'b': 5}), at(0));
    marks.observe(_state({'a': 3, 'b': 6}), at(50));

    final active = marks.active(at(60));
    expect(active.map((m) => (m.profileId, m.amount)), [('a', 2)]);
  });

  test('тот же снимок повторно не учитывается; метка живёт lifetime', () {
    final marks = DamageMarks();
    final hit = _state({'a': 4});

    marks.observe(_state({'a': 5}), at(0));
    marks.observe(hit, at(50));
    marks.observe(hit, at(60));

    expect(marks.active(at(100)), hasLength(1));
    expect(marks.active(at(100)).single.progress(at(50 + DamageMarks.lifetime.inMilliseconds ~/ 2)), closeTo(0.5, 0.01));
    expect(marks.active(at(50 + DamageMarks.lifetime.inMilliseconds)), isEmpty);
  });

  test('удары меча подряд (каждые 0.2 с) — отдельные метки', () {
    final marks = DamageMarks();

    marks.observe(_state({'a': 10}), at(0));
    marks.observe(_state({'a': 8}), at(50));
    marks.observe(_state({'a': 6}), at(250));

    expect(marks.active(at(300)).map((m) => m.amount), [2, 2]);
  });
}
