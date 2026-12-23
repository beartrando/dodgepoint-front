import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/ui/widgets/effects_bar.dart';
import 'package:front/features/game/ui/widgets/upgrade_button.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/features/game/ui/widgets/weapon_pick_prompt.dart';
import 'package:front/features/game/ui/widgets/winner_panel.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Новый тип «мечи» (TASK-178), апгрейд и победа (TASK-179).
void main() {
  Future<void> show(WidgetTester tester, Widget child, {Locale locale = const Locale('ru')}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pump();
  }

  const swordsman = BattleParticipant(
    profileId: 'me',
    state: ParticipantState.active,
    connected: true,
    position: Vec2.zero,
    velocity: Vec2.zero,
    radius: 18,
    lives: 10,
    invulnerableUntil: null,
    targetId: null,
    aim: Vec2.zero,
    primary: BattleWeapon(WeaponPattern.unknown, Rarity.common, WeaponType.swords),
    skin: SwordSkin.paper,
  );

  test('снимок: вид «мечи», кнопка апгрейда, победитель, «+1»', () {
    final battle = BattleConverter.fromProto(battle_proto.BattleObject()
      ..id = 'b'
      ..championId = 'winner'
      ..participants.add(battle_proto.BattleParticipant()
        ..profileId = 'me'
        ..skin = battle_proto.SwordSkin.SWORD_SKIN_BLADE
        ..canUpgrade = true)
      ..pickups.add(battle_proto.BattlePickup()..bonus = battle_proto.BonusKind.BONUS_SWORD));

    expect([battle.championId, battle.participants.single.skin, battle.participants.single.canUpgrade], ['winner', SwordSkin.blade, true]);
    expect(battle.pickups.single.bonus, BonusKind.sword);
    expect(BattleConverter.fromProto(battle_proto.BattleObject()).championId, isNull);
  });

  test('нажатие уходит сразу и один раз', () {
    var sent = 0;
    final controls = GameControls()..onPick = () => sent++;

    controls.requestUpgrade();
    expect(sent, 1);

    final intent = controls.takeIntent();
    expect([intent.upgrade, intent.pick, intent.isIdle], [true, false, false]);
    expect(BattleConverter.intentToProto(intent).upgrade, isTrue);
    expect(controls.takeIntent().upgrade, isFalse);
    expect(const BattleIntent().isIdle, isTrue);
  });

  for (final size in const [Size(800, 360), Size(390, 844)]) {
    testWidgets('кнопка — над кругом правого стика, на экране $size', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var pressed = 0;
      final zone = size.height * 0.55;

      await show(
        tester,
        Stack(children: [
          Positioned(
            right: 0,
            bottom: 0,
            width: size.width / 2,
            height: zone,
            child: VirtualJoystick(key: const ValueKey('stick'), onChanged: (_) {}),
          ),
          Positioned(
            right: 0,
            width: size.width / 2,
            bottom: UpgradeButton.bottom(zone),
            child: Center(child: UpgradeButton(onPressed: () => pressed++)),
          ),
        ]),
      );

      final button = tester.getRect(find.byKey(const ValueKey('upgradeButton')));
      final stickTop = size.height - zone * 0.325 - 56;
      expect(button.bottom, lessThanOrEqualTo(stickTop));
      expect(button.top, greaterThan(0));
      expect(button.center.dx, closeTo(size.width * 0.75, 1));

      await tester.tap(find.text('Апгрейд'));
      expect(pressed, 1);
    });
  }

  testWidgets('победа: имя появляется, когда профиль загрузился; через 10 с — в лобби, один раз', (tester) async {
    var exits = 0;
    String? name;

    await show(tester, WinnerPanel(name: () => name, onExit: () => exits++));
    expect(find.text('Победитель: …'), findsOneWidget);

    name = 'Oleksii';
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Победитель: Oleksii'), findsOneWidget);
    expect(find.text('В лобби (9)'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    expect(exits, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(exits, 1);
    await tester.pump(const Duration(seconds: 5));
    expect(exits, 1);
  });

  testWidgets('победа: в лобби — кнопкой, отсчёт больше не выходит', (tester) async {
    var exits = 0;

    await show(tester, WinnerPanel(name: () => 'A', onExit: () => exits++));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(const Duration(seconds: 12));
    expect(exits, 1);
  });

  testWidgets('тексты есть на всех языках', (tester) async {
    final seen = <String>{};

    expect(S.delegate.supportedLocales, hasLength(18));
    for (final locale in S.delegate.supportedLocales) {
      final s = await S.load(locale);
      expect(s.battleWinner('Ann'), contains('Ann'));
      expect([s.gameUpgrade, s.skinBladeInfo, s.plusBlade], everyElement(isNotEmpty));
      seen.add(s.skinBladeInfo);
    }
    expect(seen, hasLength(18));
    await S.load(const Locale('ru'));
  });

  testWidgets('подсказка: «взрыв» мечнику — «Мечи», «+1» — меч его вида; стрелку — взрыв', (tester) async {
    BattlePickup pickup(BonusKind bonus) => BattlePickup(id: 'p', position: Vec2.zero, radius: 14, bonus: bonus);

    await show(tester, WeaponPickPrompt(pickup: pickup(BonusKind.blast), me: swordsman));
    expect(find.text('Мечи'), findsOneWidget);
    expect(find.text('Вдвое сильнее камня, ножниц и бумаги'), findsOneWidget);

    await show(tester, WeaponPickPrompt(pickup: pickup(BonusKind.sword), me: swordsman));
    expect(find.text('+1 бумага'), findsOneWidget);

    await show(tester, WeaponPickPrompt(pickup: pickup(BonusKind.blast)));
    expect(find.text('Взрыв'), findsOneWidget);
  });

  testWidgets('действие «взрыва» у мечника — значок мечей', (tester) async {
    final now = DateTime(2026);
    final effects = [BattleEffect(kind: BonusKind.blast, rarity: Rarity.common, until: now.add(const Duration(seconds: 7)))];

    await show(tester, EffectsBar(effects: effects, now: now, swordsman: true));
    expect(find.byIcon(Icons.flare), findsNothing);
    expect(find.text('7'), findsOneWidget);

    await show(tester, EffectsBar(effects: effects, now: now));
    expect(find.byIcon(Icons.flare), findsOneWidget);
  });
}
