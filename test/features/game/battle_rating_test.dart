import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/presentation/battle_rating_poller.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Рейтинг битвы (DODGEPOINT-19) с ником и аватаром (DODGEPOINT-20).
void main() {
  const me = 'me-0000-1111';
  const bot = 'bot-2222-3333';

  BattleRating rating(List<BattleRatingRow> rows, {bool isFinal = false}) => BattleRating(rows, isFinal: isFinal);

  test('TASK-237: ответ сервера — строки в его порядке; битва неизвестна или старый ответ — null', () {
    final parsed = BattleClient.parseRating(
      '{"rating":{"rows":[{"profileId":"$bot","items":7,"blades":true},'
      '{"profileId":"$me","hitsDealt":3,"hitsTaken":2,"eliminations":1,"items":40}],"final":true}}',
    )!;

    expect(
      [for (final r in parsed.rows) (r.profileId, r.items, r.blades, r.hitsDealt, r.hitsTaken, r.eliminations)],
      [(bot, 7, true, 0, 0, 0), (me, 40, false, 3, 2, 1)],
    );
    expect(parsed.isFinal, isTrue);
    expect([BattleClient.parseRating('{}'), BattleClient.parseRating('')], [null, null]);
  });

  group('BattleRatingPoller', () {
    test('держит рейтинг текущей битвы в порядке сервера (TASK-237)', () async {
      final poller = BattleRatingPoller(
        getRating: (_) async => rating(const [
            BattleRatingRow(profileId: bot, hitsDealt: 1),
            BattleRatingRow(profileId: me, hitsDealt: 4),
          ]),
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      await poller.refresh();
      await Future<void>.delayed(Duration.zero);

      expect(poller.rating.value.map((r) => r.profileId), [bot, me]);
      poller.dispose();
    });

    test('TASK-255: у наблюдателя рейтинг и итог отстают вместе с боем', () async {
      var now = DateTime(2026);
      var hits = 1;
      var isFinal = false;
      var asked = 0;
      final poller = BattleRatingPoller(
        getRating: (_) async {
          asked++;
          return rating([BattleRatingRow(profileId: bot, hitsDealt: hits)], isFinal: isFinal);
        },
        interval: const Duration(hours: 1),
        now: () => now,
      )..delay = const Duration(seconds: 5);
      Future<int?> shown() async {
        await poller.refresh();
        return poller.rating.value.firstOrNull?.hitsDealt;
      }

      poller.watch('b1');
      await Future<void>.delayed(Duration.zero);
      now = now.add(const Duration(seconds: 3));
      (hits, isFinal) = (9, true);
      expect(await shown(), isNull);

      now = now.add(const Duration(seconds: 2));
      expect(await shown(), 1);
      now = now.add(const Duration(seconds: 3));
      expect(await shown(), 9);
      // После итога сервер не спрашиваем.
      expect(asked, 2);
      poller.dispose();
    });

    test('выбыл — своя строка остаётся с последним счётом, в конце, отмечена', () async {
      var rows = const [
        BattleRatingRow(profileId: me, hitsDealt: 3, eliminations: 1),
        BattleRatingRow(profileId: bot, hitsDealt: 1),
      ];
      final poller = BattleRatingPoller(
        getRating: (_) async => rating(rows),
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
        getRating: (_) async {
          if (fail) throw Exception('network');
          return rating(const [BattleRatingRow(profileId: me, hitsDealt: 2)]);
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
      final pending = Completer<BattleRating?>();
      final poller = BattleRatingPoller(
        getRating: (id) => id == 'b1' ? pending.future : Future.value(null),
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      poller.watch('b2');
      pending.complete(rating(const [BattleRatingRow(profileId: me, hitsDealt: 9)]));
      await Future<void>.delayed(Duration.zero);

      expect(poller.battleId, 'b2');
      expect(poller.rating.value, isEmpty);
      poller.dispose();
    });

    test('запрос по прежней битве ещё идёт — первый опрос новой не пропускается', () async {
      final pending = Completer<BattleRating?>();
      final requested = <String>[];
      final poller = BattleRatingPoller(
        getRating: (id) {
          requested.add(id);
          return id == 'b1'
              ? pending.future
              : Future.value(rating(const [BattleRatingRow(profileId: me, hitsDealt: 4)]));
        },
        interval: const Duration(hours: 1),
      );

      poller.watch('b1');
      poller.watch('b2');
      await Future<void>.delayed(Duration.zero);

      expect(requested, ['b1', 'b2']);
      expect(poller.rating.value.single.hitsDealt, 4);

      pending.complete(rating(const [BattleRatingRow(profileId: me, hitsDealt: 9)]));
      await Future<void>.delayed(Duration.zero);
      expect(poller.rating.value.single.hitsDealt, 4);
      poller.dispose();
    });

    test('битва завершилась — последний рейтинг остаётся, опрос прекращается', () async {
      var calls = 0;
      final poller = BattleRatingPoller(
        getRating: (_) async {
          calls++;
          return rating(const [BattleRatingRow(profileId: me, hitsDealt: 7)], isFinal: true);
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
      ParticipantProfiles profiles,
    ) {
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
            body: RatingTable(rows: rows, myId: me, profiles: profiles),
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
        await pump(tester, const [
          BattleRatingRow(profileId: bot, hitsDealt: 1, items: 25, blades: true),
          BattleRatingRow(profileId: me, hitsDealt: 5, hitsTaken: 77, items: 1378),
          BattleRatingRow(profileId: 'gone', hitsDealt: 9, items: 3, out: true),
        ], ParticipantProfiles());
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
