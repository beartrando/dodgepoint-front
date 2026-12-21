import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/ui/widgets/game_over_panel.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Кнопка «Смотреть» после выбывания (TASK-113).
void main() {
  Future<void> show(WidgetTester tester, {VoidCallback? onWatch}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: GameOverPanel(title: 'Итог', onRestart: () {}, onExit: () {}, onWatch: onWatch),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('бой идёт — кнопка есть и нажимается; закончился — её нет', (tester) async {
    var watched = 0;

    await show(tester, onWatch: () => watched++);
    await tester.tap(find.text('Смотреть'));
    expect(watched, 1);

    await show(tester);
    expect(find.text('Смотреть'), findsNothing);
  });
}
