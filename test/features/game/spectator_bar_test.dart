import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/ui/widgets/spectator_bar.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Зритель видит число мечей того, за кем наблюдает (TASK-119).
void main() {
  Future<void> show(WidgetTester tester, BattleWeapon? weapon) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(
        body: SpectatorBar(name: 'Bot', weapon: weapon, power: 6, onPrevious: () {}, onNext: () {}),
      ),
    ),
  );

  testWidgets('под ником — число мечей; без оружия его нет', (tester) async {
    await show(tester, const BattleWeapon(WeaponPattern.unknown, Rarity.common, WeaponType.swords));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);

    await show(tester, null);
    await tester.pumpAndSettle();
    expect(find.text('Bot'), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });
}
