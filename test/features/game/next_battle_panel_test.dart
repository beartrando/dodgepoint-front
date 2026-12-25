import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/features/game/ui/widgets/next_battle_panel.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// После конца боя зритель переходит в следующий (TASK-200).
void main() {
  late List<String> opened;
  late int exits;
  late int searches;

  setUp(() {
    opened = [];
    exits = 0;
    searches = 0;
  });

  Future<void> show(WidgetTester tester, Future<String?> Function() find) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [S.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: S.delegate.supportedLocales,
        home: NextBattlePanel(
          title: () => 'Итог',
          find: () {
            searches++;
            return find();
          },
          onNext: opened.add,
          onExit: () => exits++,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> seconds(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pump();
  }

  testWidgets('спрашивает и отсчитывает; время вышло — открывает следующий один раз', (tester) async {
    await show(tester, () async => 'b2');
    expect(find.text('Подключиться к следующему бою?'), findsOneWidget);
    expect(find.text('Смотреть (10)'), findsOneWidget);

    await seconds(tester, 9);
    expect(find.text('Смотреть (1)'), findsOneWidget);
    expect(opened, isEmpty);

    await seconds(tester, 1);
    expect(opened, ['b2']);
    await seconds(tester, 10);
    expect(opened, ['b2']);
  });

  testWidgets('кнопка — сразу', (tester) async {
    await show(tester, () async => 'b2');
    await tester.tap(find.text('Смотреть (10)'));
    await tester.pump();
    expect(opened, ['b2']);
  });

  testWidgets('отказ — в лобби, следующий сам не открывается, даже если поиск уже шёл', (tester) async {
    await show(tester, () => Future.delayed(const Duration(seconds: 2), () => 'b2'));
    await seconds(tester, 10);
    await tester.tap(find.text('В лобби'));
    await seconds(tester, 20);
    expect(exits, 1);
    expect(opened, isEmpty);
  });

  testWidgets('боёв нет или сервер не отвечает — ждёт и открывает появившийся', (tester) async {
    await show(tester, () async => searches == 1 ? null : searches == 2 ? throw Exception('сеть') : 'b3');
    await seconds(tester, 10);
    expect(find.text('Ждём следующий бой…'), findsOneWidget);
    expect(opened, isEmpty);

    await seconds(tester, 3);
    expect(opened, isEmpty);
    await seconds(tester, 3);
    expect(opened, ['b3']);
  });

  testWidgets('экран закрыт — поиск прекращается', (tester) async {
    await show(tester, () async => null);
    await tester.pumpWidget(const SizedBox());
    await seconds(tester, 20);
    expect(searches, 0);
  });
}
