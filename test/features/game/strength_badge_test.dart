import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/strength_badge.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Жизни и сила рядом, вверху справа (TASK-276).
void main() {
  BattleParticipant fighter(WeaponType type, {ParticipantState state = ParticipantState.active}) => BattleParticipant(
    profileId: 'me', state: state, connected: true, position: Vec2.zero, velocity: Vec2.zero, radius: 18, lives: 888, invulnerableUntil: null,
    targetId: null, aim: Vec2.zero, power: 776, primary: BattleWeapon(WeaponPattern.single, Rarity.common, type),
    swords: type == WeaponType.swords ? const [BattleSwordRow(count: 777, phase: 0, spin: 0, hilt: 0, length: 0)] : const [],
  );

  Future<void> show(WidgetTester tester, double width, {required BattleParticipant me, bool melee = false}) async {
    tester.view.physicalSize = Size(width, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final battle = BattleState(
      id: 'b', status: BattleStatus.started, mapWidth: 400, mapHeight: 400, projectiles: const [], pickups: const [], receivedAt: DateTime.now(),
      participants: [me], viewAngle: melee ? 120 : 0, meleeDamage: 1,
    );
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: GameHud(players: 20, lives: me.lives, remainingMs: melee ? 899000 : 0, onBack: () {}, onRating: () {}, strength: StrengthBadge(battle: battle, fighter: me)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('сила сразу за жизнями, на узком экране ничего не вылезает', (tester) async {
    for (final width in [320.0, 412.0]) {
      for (final (type, melee) in [(WeaponType.shooting, false), (WeaponType.swords, false), (WeaponType.shooting, true)]) {
        await show(tester, width, me: fighter(type), melee: melee);
        expect(tester.takeException(), isNull);
        final lives = tester.getRect(find.byKey(const ValueKey('lives')));
        final strength = tester.getRect(find.text('777'));

        expect(strength.left - lives.right, inInclusiveRange(10, 60));
        expect(strength.center.dy, closeTo(lives.center.dy, 4));
        expect(strength.right, lessThan(width));
        if (Platform.environment['SHOTS'] case final dir?) {
          await tester.runAsync(() async {
            final image = await tester.firstRenderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary)).toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$dir/hud-${width.toInt()}-${type.name}-$melee.png').writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
      }
    }
  });

  testWidgets('выбывший — без силы', (tester) async {
    await show(tester, 412, me: fighter(WeaponType.shooting, state: ParticipantState.eliminated));
    expect(find.text('777'), findsNothing);
  });
}
