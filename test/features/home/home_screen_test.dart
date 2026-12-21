import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/home/ui/home_screen.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/localization/locale_provider.dart';

/// Главный экран (TASK-108): «Играть» — к списку боёв, рядом только «Тренировка».
void main() {
  testWidgets('«Играть» открывает список боёв; кнопок «Бои» и «Без ботов» нет', (tester) async {
    final opened = <String?>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localeProvider.overrideWith((ref) async => const Locale('ru'))],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: S.delegate.supportedLocales,
          home: const HomeScreen(),
          onGenerateRoute: (settings) {
            opened.add(settings.name);
            return MaterialPageRoute<void>(settings: settings, builder: (_) => const Scaffold());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Бои'), findsNothing);
    expect(find.text('Без ботов'), findsNothing);

    for (final key in ['play', 'playTraining']) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
    expect(opened, ['/battles', '/battle/training']);
  });
}
