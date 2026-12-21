import 'dart:async';
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/common/error.pb.dart' as error_proto;
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_channel.dart';
import 'package:front/features/game/presentation/battle_join_flow.dart';

BattleProperties _props(BattleStatus status, {String id = 'b1', bool map = false}) => BattleProperties(
      id: id,
      status: status,
      playerIds: const ['me'],
      mapWidth: map ? 2000 : 0,
      mapHeight: map ? 2000 : 0,
    );

error_proto.ErrorObject _notFound() => error_proto.ErrorObject(code: error_proto.ErrorCode.NOT_FOUND);

/// Ручной таймер: срабатывает по [_Harness.tick].
class _ManualTimer implements Timer {
  final void Function() callback;
  bool _active = true;

  _ManualTimer(this.callback);

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

class _Harness {
  /// Ответы initBattle: свойства, null или исключение (бросается).
  final Queue<Object?> initResponses;
  final Queue<BattleProperties?> propertiesResponses;
  final List<String?> initCalls = [];
  final List<String> starts = [];
  final List<_ManualTimer> timers = [];
  late final BattleJoinFlow flow;
  DateTime time = DateTime.utc(2026);

  _Harness({List<Object?> init = const [], List<BattleProperties?> properties = const []})
      : initResponses = Queue.of(init),
        propertiesResponses = Queue.of(properties) {
    flow = BattleJoinFlow(
      init: (battleId) async {
        initCalls.add(battleId);
        final response = initResponses.isEmpty ? null : initResponses.removeFirst();
        if (response is BattleProperties?) return response;
        throw response;
      },
      getProperties: (battleId) async => propertiesResponses.isEmpty ? null : propertiesResponses.removeFirst(),
      sendStart: starts.add,
      onProperties: (_) {},
      maxStartRejections: 3,
      now: () => time,
      schedule: (delay, callback) {
        final timer = _ManualTimer(callback);
        timers.add(timer);
        return timer;
      },
    );
  }

  /// Запустить все активные таймеры и дождаться ответов.
  Future<void> tick() async {
    final due = timers.where((t) => t.isActive).toList();
    timers.clear();
    for (final timer in due) {
      timer._active = false;
      timer.callback();
    }
    await pumpEventQueue();
  }

  Future<void> begin() async {
    flow.begin();
    await pumpEventQueue();
  }
}

void main() {
  group('BattleJoinFlow', () {
    test('queued battle: initBattle repeats as a heartbeat, then start once the map is known', () async {
      final h = _Harness(
        init: [_props(BattleStatus.created), _props(BattleStatus.created), _props(BattleStatus.matched)],
        properties: [_props(BattleStatus.started, map: true)],
      );

      await h.begin();
      expect(h.flow.stage.value, BattleJoinStage.queued);

      await h.tick();
      expect(h.initCalls, [null, 'b1']);

      await h.tick();
      expect(h.flow.stage.value, BattleJoinStage.connecting);
      // В свойствах matchmaking карты нет — start ждёт её из getBattleProperties.
      expect(h.starts, isEmpty);

      await h.tick();
      expect(h.starts, ['b1']);

      h.flow.onStartResult(const BattleStartResult('b1', true));
      expect(h.flow.stage.value, BattleJoinStage.joined);
    });

    test('rejected start is retried each interval; after the limit initBattle runs again', () async {
      final h = _Harness(init: [
        _props(BattleStatus.started, map: true),
        _props(BattleStatus.started, map: true),
      ]);

      await h.begin();
      expect(h.starts, ['b1']);

      h.flow.onStartResult(const BattleStartResult('b1', false));
      await h.tick();
      h.flow.onStartResult(const BattleStartResult('b1', false));
      await h.tick();
      expect(h.starts, ['b1', 'b1', 'b1']);

      h.flow.onStartResult(const BattleStartResult('b1', false));
      await h.tick();
      expect(h.initCalls, [null, 'b1']);
      expect(h.starts, hasLength(4));
    });

    test('TASK-34: Play Again returns to the same battle; temporary engine rejections end in joined', () async {
      final h = _Harness(init: [
        _props(BattleStatus.started, map: true),
        _props(BattleStatus.started, map: true),
      ]);

      await h.begin();
      h.flow.onStartResult(const BattleStartResult('b1', true));
      expect(h.flow.stage.value, BattleJoinStage.joined);

      // Выбыл, «Заново»: matchmaking вернул ту же битву.
      await h.begin();
      expect(h.initCalls, [null, null]);
      expect(h.flow.stage.value, BattleJoinStage.connecting);
      expect(h.starts, ['b1', 'b1']);

      // engine ещё не получил приём (not_admitted / battle_not_found) — повтор BattleStart.
      h.flow.onStartResult(const BattleStartResult('b1', false));
      await h.tick();
      expect(h.starts, ['b1', 'b1', 'b1']);

      h.flow.onStartResult(const BattleStartResult('b1', true));
      expect(h.flow.stage.value, BattleJoinStage.joined);
    });

    test('result for another battle is ignored', () async {
      final h = _Harness(init: [_props(BattleStatus.started, map: true)]);

      await h.begin();
      h.flow.onStartResult(const BattleStartResult('other', true));

      expect(h.flow.stage.value, BattleJoinStage.connecting);
    });

    test('battle cancelled before the player connected', () async {
      final h = _Harness(
        init: [_props(BattleStatus.matched)],
        properties: [_props(BattleStatus.cancelled)],
      );

      await h.begin();
      await h.tick();

      expect(h.flow.stage.value, BattleJoinStage.cancelled);
      expect(h.starts, isEmpty);
    });

    test('TASK-17: engine never brings the battle up: initBattle once more, then unavailable', () async {
      final h = _Harness(init: [_props(BattleStatus.matched), _props(BattleStatus.matched)]);

      await h.begin();
      for (var second = 0; second < 60; second++) {
        h.time = h.time.add(const Duration(seconds: 1));
        await h.tick();
      }

      expect(h.initCalls, [null, 'b1']);
      expect(h.flow.stage.value, BattleJoinStage.unavailable);
      expect(h.timers.where((t) => t.isActive), isEmpty);

      // «Заново» — вход с начала.
      h.initResponses.add(_props(BattleStatus.started, map: true));
      await h.begin();
      expect(h.flow.stage.value, BattleJoinStage.connecting);
      expect(h.starts, ['b1']);
    });

    test('TASK-17: initBattle never answers: unavailable', () async {
      final h = _Harness();

      await h.begin();
      for (var second = 0; second < 31; second++) {
        h.time = h.time.add(const Duration(seconds: 1));
        await h.tick();
      }

      expect(h.flow.stage.value, BattleJoinStage.unavailable);
    });

    test('TASK-17: waiting for opponents in the queue is not limited', () async {
      final h = _Harness(init: List.filled(100, _props(BattleStatus.created)));

      await h.begin();
      for (var second = 0; second < 90; second++) {
        h.time = h.time.add(const Duration(seconds: 1));
        await h.tick();
      }

      expect(h.flow.stage.value, BattleJoinStage.queued);
    });

    test('restart forgets the previous battle', () async {
      final h = _Harness(init: [_props(BattleStatus.created), _props(BattleStatus.created, id: 'b2')]);

      await h.begin();
      await h.begin();

      expect(h.initCalls, [null, null]);
      expect(h.flow.battleId, 'b2');
    });
    test('battle not found while queued: next initBattle goes without the id', () async {
      final h = _Harness(init: [
        _props(BattleStatus.created),
        _notFound(),
        _props(BattleStatus.created, id: 'b2'),
      ]);

      await h.begin();
      await h.tick();
      expect(h.flow.battleId, isNull);
      expect(h.flow.stage.value, BattleJoinStage.searching);

      await h.tick();
      expect(h.initCalls, [null, 'b1', null]);
      expect(h.flow.battleId, 'b2');
      expect(h.flow.stage.value, BattleJoinStage.queued);
    });

    test('other errors: initBattle repeats with the same id', () async {
      final h = _Harness(init: [
        _props(BattleStatus.created),
        error_proto.ErrorObject(code: error_proto.ErrorCode.SERVICE_UNAVAILABLE),
        Exception('network'),
        _props(BattleStatus.created),
      ]);

      await h.begin();
      await h.tick();
      await h.tick();
      await h.tick();

      expect(h.initCalls, [null, 'b1', 'b1', 'b1']);
      expect(h.flow.battleId, 'b1');
      expect(h.flow.stage.value, BattleJoinStage.queued);
    });

    test('battle not found on re-init after start rejections: looks for a new battle', () async {
      final h = _Harness(init: [
        _props(BattleStatus.started, map: true),
        _notFound(),
        _props(BattleStatus.created, id: 'b2'),
      ]);

      await h.begin();
      for (var i = 0; i < 3; i++) {
        h.flow.onStartResult(const BattleStartResult('b1', false));
        await h.tick();
      }
      expect(h.initCalls, [null, 'b1']);
      expect(h.flow.stage.value, BattleJoinStage.searching);

      await h.tick();
      expect(h.initCalls, [null, 'b1', null]);
      expect(h.flow.battleId, 'b2');
      expect(h.flow.stage.value, BattleJoinStage.queued);
    });
  });

  group('Вход в выбранный бой (TASK-100)', () {
    test('первый запрос — с его id; пустили — обычный вход', () async {
      final h = _Harness(init: [_props(BattleStatus.started, id: 'chosen', map: true)]);

      h.flow.begin(battleId: 'chosen');
      expect(h.flow.isEntering, isTrue);
      await pumpEventQueue();

      expect(h.initCalls, ['chosen']);
      expect(h.starts, ['chosen']);
      expect(h.flow.isEntering, isFalse);
    });

    test('закончился или заполнен — отказ, другой бой не ищется', () async {
      final h = _Harness(init: [_notFound(), _props(BattleStatus.started, id: 'other', map: true)]);

      h.flow.begin(battleId: 'chosen');
      await pumpEventQueue();
      await h.tick();

      expect(h.flow.stage.value, BattleJoinStage.rejected);
      expect(h.initCalls, ['chosen']);
    });

    test('уже пустили, потом битвы не стало — как обычно, новая', () async {
      final h = _Harness(init: [_props(BattleStatus.created, id: 'chosen'), _notFound()]);

      h.flow.begin(battleId: 'chosen');
      await pumpEventQueue();
      await h.tick();

      expect(h.flow.stage.value, BattleJoinStage.searching);
    });
  });
}
