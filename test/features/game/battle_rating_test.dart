import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_properties.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/battle_rating_poller.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Рейтинг битвы (DODGEPOINT-19) с ником и аватаром (DODGEPOINT-20).
void main() {
  const me = 'me-0000-1111';
  const bot = 'bot-2222-3333';

  BattleProperties properties({List<BattleRatingRow> rating = const [], BattleStatus status = BattleStatus.started}) =>
      BattleProperties(
        id: 'b1',
        status: status,
        playerIds: const [me, bot],
        mapWidth: 2000,
        mapHeight: 2000,
        rating: rating,
      );

  group('BattleRatingRow.sorted', () {
    test('по исходящим попаданиям, при равенстве — по выбиваниям, затем по входящим', () {
      final sorted = BattleRatingRow.sorted(const [
        BattleRatingRow(profileId: 'a', hitsDealt: 2, eliminations: 0, hitsTaken: 1),
        BattleRatingRow(profileId: 'b', hitsDealt: 5),
        BattleRatingRow(profileId: 'c', hitsDealt: 2, eliminations: 1, hitsTaken: 4),
        BattleRatingRow(profileId: 'd', hitsDealt: 2, eliminations: 0, hitsTaken: 0),
      ]);

      expect(sorted.map((r) => r.profileId), ['b', 'c', 'd', 'a']);
    });
  });

  group('BattleConverter: рейтинг в свойствах', () {
    test('строки рейтинга из proto', () {
      final converted = BattleConverter.propertiesFromProto(
        battle_proto.BattleProperties()
          ..id = 'b1'
          ..status = battle_proto.BattleStatus.STARTED
          ..rating.add(
            battle_proto.BattleRatingRow()
              ..profileId = me
              ..hitsDealt = 3
              ..hitsTaken = 2
              ..eliminations = 1,
          ),
      );

      final row = converted.rating.single;
      expect([row.profileId, row.hitsDealt, row.hitsTaken, row.eliminations], [me, 3, 2, 1]);
    });

    test('свойства без рейтинга (старый сервер) — пустой список', () {
      expect(BattleConverter.propertiesFromProto(battle_proto.BattleProperties()..id = 'b1').rating, isEmpty);
    });
  });

  group('BattleRatingPoller', () {
    test('держит отсортированный рейтинг текущей битвы', () async {
      final poller = BattleRatingPoller(
        getProperties: (_) async => properties(
          rating: const [
            BattleRatingRow(profileId: me, hitsDealt: 1),
            BattleRatingRow(profileId: bot, hitsDealt: 4),
          ],
        ),
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      await poller.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(poller.rating.value.map((r) => r.profileId), [bot, me]);
      poller.dispose();
    });

    test('выбыл — своя строка остаётся с последним счётом, на своём месте, отмечена', () async {
      var rows = const [
        BattleRatingRow(profileId: me, hitsDealt: 3, eliminations: 1),
        BattleRatingRow(profileId: bot, hitsDealt: 1),
      ];
      final poller = BattleRatingPoller(
        getProperties: (_) async => properties(rating: rows),
        interval: const Duration(hours: 1),
        myId: me,
      );

      poller.watch('b1');
      await Future<void>.delayed(Duration.zero);
      rows = const [BattleRatingRow(profileId: bot, hitsDealt: 5)];
      await poller.refresh();

      final mine = poller.rating.value.last;
      expect(poller.rating.value.map((r) => r.profileId), [bot, me]);
      expect([mine.hitsDealt, mine.eliminations, mine.out], [3, 1, true]);

      // Новая битва — прежняя своя строка не переносится.
      poller.watch('b2');
      await Future<void>.delayed(Duration.zero);
      expect(poller.rating.value.map((r) => r.profileId), [bot]);
      poller.dispose();
    });

    test('ошибка запроса — остаётся прежний рейтинг', () async {
      var fail = false;
      final poller = BattleRatingPoller(
        getProperties: (_) async {
          if (fail) throw Exception('network');
          return properties(rating: const [BattleRatingRow(profileId: me, hitsDealt: 2)]);
        },
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      await Future<void>.delayed(Duration.zero);
      fail = true;
      await poller.refresh();

      expect(poller.rating.value.single.hitsDealt, 2);
      poller.dispose();
    });

    test('новая битва — рейтинг с нуля; ответ по прежней битве не применяется', () async {
      final pending = Completer<BattleProperties?>();
      final poller = BattleRatingPoller(
        getProperties: (id) => id == 'b1' ? pending.future : Future.value(null),
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      poller.watch('b2');
      pending.complete(properties(rating: const [BattleRatingRow(profileId: me, hitsDealt: 9)]));
      await Future<void>.delayed(Duration.zero);

      expect(poller.battleId, 'b2');
      expect(poller.rating.value, isEmpty);
      poller.dispose();
    });

    test('запрос по прежней битве ещё идёт — первый опрос новой не пропускается', () async {
      final pending = Completer<BattleProperties?>();
      final requested = <String>[];
      final poller = BattleRatingPoller(
        getProperties: (id) {
          requested.add(id);
          return id == 'b1'
              ? pending.future
              : Future.value(properties(rating: const [BattleRatingRow(profileId: me, hitsDealt: 4)]));
        },
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      poller.watch('b2');
      await Future<void>.delayed(Duration.zero);

      expect(requested, ['b1', 'b2']);
      expect(poller.rating.value.single.hitsDealt, 4);

      pending.complete(properties(rating: const [BattleRatingRow(profileId: me, hitsDealt: 9)]));
      await Future<void>.delayed(Duration.zero);
      expect(poller.rating.value.single.hitsDealt, 4);
      poller.dispose();
    });

    test('битва завершилась — последний рейтинг остаётся, опрос прекращается', () async {
      var calls = 0;
      final poller = BattleRatingPoller(
        getProperties: (_) async {
          calls++;
          return properties(
            status: BattleStatus.finished,
            rating: const [BattleRatingRow(profileId: me, hitsDealt: 7)],
          );
        },
        interval: const Duration(milliseconds: 10),
      );

      poller.watch('b1');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(calls, 1);
      expect(poller.rating.value.single.hitsDealt, 7);
      poller.dispose();
    });
  });

  group('RatingTable', () {
    Future<void> pump(
      WidgetTester tester,
      List<BattleRatingRow> rows,
      ParticipantProfiles profiles, {
      List<BattleParticipant> ranked = const [],
    }) {
      return tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          locale: const Locale('ru'),
          home: Scaffold(
            body: RatingTable(rows: rows, ranked: ranked, myId: me, profiles: profiles),
          ),
        ),
      );
    }

    testWidgets('выбывший — с пометкой «выбыл»', (tester) async {
      await pump(tester, const [BattleRatingRow(profileId: me, hitsDealt: 2, out: true)], ParticipantProfiles());
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ratingOut:$me')), findsOneWidget);
      expect(find.textContaining('выбыл'), findsOneWidget);
    });

    testWidgets('ник и счётчики; ник не загружен — короткий id', (tester) async {
      final profiles = ParticipantProfiles()..set(me, avatar: ProfileAvatar.preset(1), nickname: 'neo');

      await pump(tester, const [
        BattleRatingRow(profileId: bot, hitsDealt: 4, hitsTaken: 1, eliminations: 2),
        BattleRatingRow(profileId: me, hitsDealt: 1, hitsTaken: 3),
      ], profiles);
      await tester.pump();

      expect(find.text('neo'), findsOneWidget);
      expect(find.text(RatingTable.shortId(bot)), findsOneWidget);
      expect(find.text('Попал'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const ValueKey('ratingRow:$bot')), matching: find.text('4')),
        findsOneWidget,
      );
    });

    for (final width in const [800.0, 304.0]) {
      testWidgets('TASK-187: порядок и число предметов, ширина $width', (tester) async {
        tester.view
          ..physicalSize = Size(width, 600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final battle = BattleConverter.fromProto(
          battle_proto.BattleObject()
            ..participants.addAll([
              for (final (id, count, progress) in [(me, 1378, 0.4), (bot, 25, 0.53)])
                battle_proto.BattleParticipant()
                  ..profileId = id
                  ..state = battle_proto.ParticipantState.PARTICIPANT_ACTIVE
                  ..victoryProgress = progress
                  ..swordRows.add(battle_proto.BattleSwordRow()..count = count),
            ]),
        );

        await pump(tester, const [
          BattleRatingRow(profileId: 'gone', hitsDealt: 9, out: true),
          BattleRatingRow(profileId: me, hitsDealt: 5, hitsTaken: 77),
          BattleRatingRow(profileId: bot, hitsDealt: 1),
        ], ParticipantProfiles(), ranked: battle.byVictory);
        await tester.pumpAndSettle();

        double top(String id) => tester.getTopLeft(find.byKey(ValueKey('ratingRow:$id'))).dy;
        Finder inRow(String id, Finder what) => find.descendant(of: find.byKey(ValueKey('ratingRow:$id')), matching: what);

        expect(tester.takeException(), isNull);
        expect([top(bot) < top(me), top(me) < top('gone')], [true, true]);
        expect(inRow(bot, find.text('25')), findsOneWidget);
        expect(inRow(bot, find.byType(WeaponGlyph)), findsOneWidget);
        expect(inRow(me, find.text('1378')), findsOneWidget);
        expect(inRow(me, find.byType(WeaponGlyph)), findsNothing);
        expect(inRow('gone', find.text('–')), findsOneWidget);
        expect(find.text('77'), width > 400 ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('своя строка выделена', (tester) async {
      await pump(tester, const [
        BattleRatingRow(profileId: bot),
        BattleRatingRow(profileId: me),
      ], ParticipantProfiles());
      await tester.pump();

      BoxDecoration? decoration(String id) =>
          tester.widget<Container>(find.byKey(ValueKey('ratingRow:$id'))).decoration as BoxDecoration?;

      expect(decoration(me)?.color, isNotNull);
      expect(decoration(bot)?.color, isNull);
    });

    testWidgets('пустой рейтинг — сообщение', (tester) async {
      await pump(tester, const [], ParticipantProfiles());
      await tester.pump();

      expect(find.byKey(const ValueKey('ratingEmpty')), findsOneWidget);
    });
  });
}
