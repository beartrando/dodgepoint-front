import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/battle.pb.dart' as battle_proto;
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/battle_converter.dart';
import 'package:front/features/game/ui/widgets/maintenance_banner.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

BattleState _battle({required bool maintenance}) => BattleConverter.fromProto(
  battle_proto.BattleObject()
    ..id = 'b'
    ..status = battle_proto.BattleStatus.STARTED
    ..maintenance = maintenance,
);

void main() {
  testWidgets('TASK-204: предупреждение поверх боя — пока сервер о выкладке сообщает', (tester) async {
    final battle = ValueNotifier<BattleState?>(null);
    addTearDown(battle.dispose);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ru'),
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
      home: Stack(fit: StackFit.expand, children: [BattleMaintenanceBanner(battle: battle)]),
    ));
    await tester.pumpAndSettle();
    final banner = find.byKey(const Key('maintenanceBanner'));
    expect(banner, findsNothing);

    battle.value = _battle(maintenance: true);
    await tester.pumpAndSettle();
    expect(banner, findsOneWidget);
    expect(tester.getTopLeft(banner).dy, lessThan(20));

    battle.value = _battle(maintenance: false);
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
  });
}
