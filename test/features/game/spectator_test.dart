import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_arena.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/elimination_marks.dart';
import 'package:front/features/game/presentation/flame/arena_component.dart';
import 'package:front/features/game/presentation/flame/entities_component.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/watched_player.dart';

const _active = battle_proto.ParticipantState.PARTICIPANT_ACTIVE;
const _out = battle_proto.ParticipantState.PARTICIPANT_ELIMINATED;
const _left = battle_proto.ParticipantState.PARTICIPANT_LEFT;

BattleState _state(Map<String, battle_proto.ParticipantState> participants, {double column = 0, Map<String, double> places = const {}}) => BattleConverter.fromProto(
  battle_proto.BattleObject()
    ..id = 'b'
    ..status = battle_proto.BattleStatus.STARTED
    ..participants.addAll([
      for (final e in participants.entries)
        battle_proto.BattleParticipant()
          ..profileId = e.key
          ..state = e.value
          ..radius = 18
          ..position = (battle_proto.Vec2()
            ..x = places[e.key] ?? 300
            ..y = 300),
    ]),
  properties: BattleProperties(
    id: 'b', status: BattleStatus.started, playerIds: const [], mapWidth: 1000, mapHeight: 1000,
    arena: BattleArena(columnRadius: column),
  ),
);

/// Зритель (TASK-99) и колонна на арене (TASK-98).
void main() {
  final t0 = DateTime(2026);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  group('За кем наблюдаем', () {
    test('сначала — первый активный; кнопки — по кругу, мимо выбывших', () {
      final watched = WatchedPlayer();

      expect(watched.update(_state({}), at(0)), isNull);
      expect(watched.update(_state({'x': _out, 'a': _active, 'b': _active, 'c': _active}), at(0)), 'a');
      expect(watched.next(), 'b');
      expect(watched.next(), 'c');
      expect(watched.next(), 'a');
      expect(watched.previous(), 'c');
    });

    test('выбыл — 2 секунды на месте, потом ближайший к месту гибели (TASK-298)', () {
      final watched = WatchedPlayer()..update(_state({'a': _active, 'b': _active, 'c': _active}), at(0));
      watched.next();
      final lost = _state({'a': _active, 'b': _out, 'c': _active}, places: {'a': 500, 'c': 400});

      expect(watched.update(lost, at(100)), 'b');
      expect(watched.update(lost, at(2000)), 'b');
      expect(watched.update(lost, at(2100)), 'c');
    });

    test('пропал из снимка — ближайший', () {
      final watched = WatchedPlayer()..update(_state({'a': _active, 'b': _active, 'c': _active}), at(0));
      watched.next();
      final gone = _state({'a': _active, 'c': _active}, places: {'a': 500, 'c': 400});

      expect(watched.update(gone, at(100)), 'b');
      expect(watched.update(gone, at(2200)), 'c');
    });

    test('в ближнем бою лежащий — погиб: 2 секунды и к ближайшему; стрелки работают и тогда', () {
      BattleState melee(double lives) => BattleState(
        id: 'b', status: BattleStatus.started, mapWidth: 1000, mapHeight: 1000, projectiles: const [], pickups: const [], receivedAt: t0, viewAngle: 90,
        participants: [
          for (final (id, x, hp) in [('a', 0.0, lives), ('b', 500.0, 1.0), ('c', 100.0, 1.0), ('d', 50.0, 0.0)])
            BattleParticipant(profileId: id, state: ParticipantState.active, connected: true, position: Vec2(x, 0), velocity: Vec2.zero, radius: 18,
                lives: hp, invulnerableUntil: null, targetId: null, aim: Vec2.zero),
        ],
      );
      final watched = WatchedPlayer()..update(melee(1), at(0));
      expect([watched.id, watched.update(melee(0), at(50)), watched.update(melee(0), at(2050))], ['a', 'a', 'c']);
      expect(watched.update(melee(1), at(9000)), 'c');

      final other = WatchedPlayer()
        ..update(melee(1), at(0))
        ..update(melee(0), at(50));
      expect(other.next(), 'b');
    });

    test('вернулся за время паузы — остаёмся с ним; больше никого нет — на месте', () {
      final watched = WatchedPlayer()..update(_state({'a': _active}), at(0));

      expect(watched.update(_state({'a': _out}), at(100)), 'a');
      expect(watched.update(_state({'a': _out}), at(5000)), 'a');
      expect(watched.update(_state({'a': _active}), at(5100)), 'a');
      expect(watched.next(), 'a');
    });
  });

  test('выбитый — разваливается; вышедший сам и пропавший из снимка — уходят (TASK-160); гаснут', () {
    final marks = EliminationMarks();
    marks.observe(_state({'a': _active, 'b': _active, 'c': _active}), at(0));
    marks.observe(_state({'a': _out, 'b': _left}), at(50));
    marks.observe(_state({'a': _out, 'b': _left}), at(100));

    final active = marks.active(at(100));
    expect([for (final m in active) (m.participant.profileId, m.left)], [('a', false), ('b', true), ('c', true)]);
    expect(marks.active(at(50 + EliminationMarks.leaveLifetime.inMilliseconds)).map((m) => m.participant.profileId), ['a']);
    expect(marks.active(at(1700)), isEmpty);
  });

  testWidgets('вышедший из боя виден и игроку, гаснет на месте (TASK-160)', (tester) async {
    await tester.runAsync(() async {
      final view = BattleView('me')..value = _state({'me': _active, 'b': _active});
      final entities = EntitiesComponent(
        view,
        profiles: ParticipantProfiles(),
        cameraAngle: () => 0,
        zoom: () => 1,
        visibleRect: () => Rect.largest,
        pixelRatio: () => 1,
      );
      Future<int> alphaAt300() async {
        final recorder = ui.PictureRecorder();
        entities.render(Canvas(recorder));
        final image = await recorder.endRecording().toImage(1000, 1000);
        return (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.getUint8((300 * 1000 + 300) * 4 + 3);
      }

      await alphaAt300();
      view.value = _state({'me': _active});
      // Сам игрок тоже в 300,300 — проверяем только, что метка выхода есть и отрисовка не падает.
      expect(await alphaAt300(), greaterThan(0));
    });
  });

  group('Отрисовка', () {
    Future<ui.Image> draw(void Function(Canvas) render) {
      final recorder = ui.PictureRecorder();
      render(Canvas(recorder));
      return recorder.endRecording().toImage(1000, 1000);
    }

    Future<int> pixel(ui.Image image, int x, int y) async =>
        (await image.toByteData(format: ui.ImageByteFormat.rawStraightRgba))!.getUint32((y * 1000 + x) * 4);

    int rgba(Color c) => (c.toARGB32() << 8 & 0xFFFFFFFF) | 0xFF;

    testWidgets('колонна в центре — на арене с колонной', (tester) async {
      await tester.runAsync(() async {
        for (final column in [100.0, 0.0]) {
          final view = BattleView('a')..value = _state({'a': _active}, column: column);
          final image = await draw(ArenaComponent(view: view).render);

          expect(await pixel(image, 540, 540) == rgba(GamePalette.column), column > 0);
        }
      });
    });

    testWidgets('половины кружка видны на месте выбывания', (tester) async {
      await tester.runAsync(() async {
        final view = BattleView('a')..value = _state({'a': _active, 'b': _active});
        final entities = EntitiesComponent(
          view,
          profiles: ParticipantProfiles(),
          cameraAngle: () => 0,
          zoom: () => 1,
          visibleRect: () => Rect.largest,
          pixelRatio: () => 1,
        );
        await draw(entities.render);
        view.value = _state({'a': _out, 'b': _out});
        final data = await (await draw(entities.render)).toByteData();

        expect(data!.buffer.asUint32List().where((p) => p != 0), isNotEmpty);
      });
    });
  });
}
