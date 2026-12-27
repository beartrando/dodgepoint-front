import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/loot_art.dart';
import 'package:front/features/game/presentation/bonus_visuals.dart';
import 'package:front/features/game/presentation/weapon_visuals.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/features/game/ui/widgets/weapon_pick_prompt.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Оружие на экране (DODGEPOINT-38): тап по правому стику, подсказка «взять»,
/// значки паттернов и лутбоксы.
void main() {
  BattleParticipant me(Vec2 position) => BattleParticipant(
    profileId: 'me',
    state: ParticipantState.active,
    connected: true,
    position: position,
    velocity: Vec2.zero,
    radius: 18,
    lives: 5,
    invulnerableUntil: null,
    targetId: null,
    aim: Vec2.zero,
  );

  BattlePickup weapon(String id, Vec2 at, {WeaponRole role = WeaponRole.primary}) =>
      BattlePickup(id: id, position: at, radius: 14, weapon: WeaponPattern.laser, role: role, rarity: Rarity.epic);

  group('VirtualJoystick: тап', () {
    Future<(int, List<Offset>)> gesture(WidgetTester tester, Future<void> Function(TestGesture g) act) async {
      var taps = 0;
      final moves = <Offset>[];
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 400,
            height: 400,
            child: VirtualJoystick(onChanged: moves.add, onTap: () => taps++),
          ),
        ),
      );
      final g = await tester.startGesture(const Offset(200, 200));
      await act(g);
      return (taps, moves);
    }

    testWidgets('короткое касание без отклонения — тап', (tester) async {
      final (taps, _) = await gesture(tester, (g) async => g.up());

      expect(taps, 1);
    });

    testWidgets('отклонение стика — не тап', (tester) async {
      final (taps, moves) = await gesture(tester, (g) async {
        await g.moveBy(const Offset(40, 0));
        await g.up();
      });

      expect(taps, 0);
      expect(moves.any((o) => o.dx > 0.5), isTrue);
    });

    testWidgets('долгое удержание — не тап', (tester) async {
      final (taps, _) = await gesture(tester, (g) async {
        await g.up(timeStamp: const Duration(milliseconds: 400));
      });

      expect(taps, 0);
    });
  });

  group('WeaponPickPrompt', () {
    test('TASK-79: ближайший предмет в пределах подхода — оружие или бонус; далёкие не в счёт', () {
      final edge = 14 + 18 + WeaponPickPrompt.approach;
      final pickups = [
        weapon('far', Vec2(edge - 5, 0)),
        weapon('near', const Vec2(40, 0)),
        const BattlePickup(id: 'bonus', position: Vec2(20, 0), radius: 14, bonus: BonusKind.heart),
        weapon('away', Vec2(edge + 500, 0)),
      ];

      expect(WeaponPickPrompt.nearby(me(Vec2.zero), pickups)!.id, 'bonus');
      expect(WeaponPickPrompt.nearby(me(Vec2.zero), pickups.where((p) => p.id != 'bonus').toList())!.id, 'near');
      expect(WeaponPickPrompt.nearby(me(Vec2(edge + 40, 0)), [pickups.first])!.id, 'far');
      expect(WeaponPickPrompt.nearby(me(Vec2(-edge, 0)), [pickups.first]), isNull);
    });

    testWidgets('TASK-55: показывает название, описание и что взять — наступить', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(
            body: WeaponPickPrompt(pickup: weapon('w', Vec2.zero, role: WeaponRole.primary)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Лазер'), findsOneWidget);
      expect(find.text('Луч насквозь — бьёт всех на линии'), findsOneWidget);
      expect(find.textContaining('Наступи'), findsOneWidget);
    });

    testWidgets('TASK-79: бонус — название, что даёт, наступить', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: const Scaffold(
            body: WeaponPickPrompt(
              pickup: BattlePickup(id: 'b', position: Vec2.zero, radius: 14, bonus: BonusKind.multishot),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Мультиатака'), findsOneWidget);
      expect(find.text('+1 снаряд в выстреле на 10 с'), findsOneWidget);
      expect(find.text('Наступи — подберёшь'), findsOneWidget);
    });

    Future<void> prompt(WidgetTester tester, BattlePickup pickup, {BattleParticipant? who}) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: Scaffold(body: WeaponPickPrompt(pickup: pickup, me: who)),
        ),
      );
      await tester.pumpAndSettle();
    }

    final swordsman = BattleParticipant(
      profileId: 'me',
      state: ParticipantState.active,
      connected: true,
      position: Vec2.zero,
      velocity: Vec2.zero,
      radius: 18,
      lives: 5,
      invulnerableUntil: null,
      targetId: null,
      aim: Vec2.zero,
      primary: const BattleWeapon(WeaponPattern.unknown, Rarity.common, WeaponType.swords),
      skin: SwordSkin.paper,
    );

    testWidgets('TASK-170: мечи на лутбоксе — камень, ножницы, бумага и кого бьют', (tester) async {
      await prompt(tester, const BattlePickup(id: 's', position: Vec2.zero, radius: 14, weaponType: WeaponType.swords, swordSkin: SwordSkin.scissors));

      expect(find.text('Ножницы'), findsOneWidget);
      expect(find.text('Сильнее бумаги, слабее камня'), findsOneWidget);
    });

    testWidgets('TASK-170, TASK-236: мечнику «+1» — его вида, мультивыстрел — рост; стрелку — как прежде', (tester) async {
      const multishot = BattlePickup(id: 'b', position: Vec2.zero, radius: 14, bonus: BonusKind.multishot);

      await prompt(tester, const BattlePickup(id: 's', position: Vec2.zero, radius: 14, bonus: BonusKind.sword), who: swordsman);
      expect(find.text('+1 бумага'), findsOneWidget);
      expect(find.text('Сильнее камня, слабее ножниц'), findsOneWidget);

      await prompt(tester, const BattlePickup(id: 'h', position: Vec2.zero, radius: 14, bonus: BonusKind.heart), who: swordsman);
      expect(find.text('+1 бумага'), findsNothing);

      await prompt(tester, multishot, who: swordsman);
      expect(find.text('Рост'), findsOneWidget);
      expect(find.text('Ты становишься больше на время'), findsOneWidget);

      await prompt(tester, multishot, who: me(Vec2.zero));
      expect(find.text('+1 бумага'), findsNothing);
      expect(find.text('Мультиатака'), findsOneWidget);
    });

    test('TASK-170: подписи камня, ножниц и бумаги есть на всех языках', () async {
      for (final locale in S.delegate.supportedLocales) {
        final s = await S.load(locale);
        for (final skin in SwordSkin.values) {
          expect(WeaponVisuals.skinName(s, skin), isNotEmpty);
          expect(WeaponVisuals.skinInfo(s, skin), isNotEmpty);
          expect(WeaponVisuals.plusOne(s, skin), startsWith('+1'));
        }
      }
    });

    test('TASK-79: у каждого бонуса есть название и описание на всех языках', () async {
      for (final locale in S.delegate.supportedLocales) {
        final s = await S.load(locale);
        for (final kind in BonusKind.values) {
          expect(BonusVisuals.name(s, kind), isNotEmpty);
          expect(BonusVisuals.info(s, kind), isNotEmpty);
          if (kind == BonusKind.heart || kind == BonusKind.weaponBoost) expect(BonusVisuals.info(s, kind), contains('5'));
          expect(BonusVisuals.swordName(s, kind), isNotEmpty);
          expect(BonusVisuals.swordInfo(s, kind), isNotEmpty);
        }
      }
    });
  });

  test('значки всех паттернов и лутбоксы всех видов рисуются', () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final art = LootArt();

    for (final pattern in WeaponPattern.values) {
      WeaponVisuals.paintGlyph(canvas, const Offset(20, 20), 24, pattern, Colors.white);
    }

    final all = [
      for (final pattern in WeaponPattern.values)
        for (final role in WeaponRole.values)
          BattlePickup(id: '$pattern$role', position: Vec2.zero, radius: 14, weapon: pattern, role: role),
      for (final role in WeaponRole.values)
        BattlePickup(id: 'swords$role', position: Vec2.zero, radius: 14, role: role, weaponType: WeaponType.swords),
      for (final bonus in BonusKind.values)
        for (final rarity in Rarity.values)
          BattlePickup(id: '$bonus$rarity', position: Vec2.zero, radius: 14, bonus: bonus, rarity: rarity),
    ];
    art.paint(canvas, [for (final p in all) (p, const Offset(50, 50))], 1.5, angle: 0.7, scale: 2);
    // Другой масштаб экрана — картинка перерисовывается.
    art.paint(canvas, [for (final p in all) (p, const Offset(50, 50))], 2.5, scale: 3);
    art.paint(canvas, const [], 2.5);
    art.dispose();

    // Поворот на угол камеры (низом вниз экрана) не оставляет холст повёрнутым.
    expect(canvas.getSaveCount(), 1);
    expect(recorder.endRecording(), isNotNull);
  });
}
