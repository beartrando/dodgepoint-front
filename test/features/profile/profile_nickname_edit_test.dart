import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/contracts/proto/common/error.pb.dart' as error_proto;
import 'package:front/domain/profile/entities/profile.dart';
import 'package:front/domain/profile/repositories/profile_repository.dart';
import 'package:front/domain/profile/repositories/profile_repository_provider.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/domain/profile/value_objects/profile_experience.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/domain/profile/value_objects/profile_level.dart';
import 'package:front/domain/profile/value_objects/profile_nickname.dart';
import 'package:front/domain/profile/value_objects/profile_rating.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/profile/ui/profile_screen.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Смена никнейма в профиле (DODGEPOINT-21).
Profile _profile(String nickname) => Profile(
      id: const ProfileId('p1'),
      nickname: ProfileNickname(nickname),
      level: const ProfileLevel(1),
      rating: const ProfileRating(1000),
      experience: const ProfileExperience(0),
      avatar: ProfileAvatar.preset(1),
    );

class _FakeRepository implements ProfileRepository {
  final List<String> updates = [];
  Future<Profile> Function(ProfileNickname nickname)? onUpdate;

  @override
  Future<Profile> update({required ProfileNickname nickname, required String avatar, String? email}) {
    updates.add(nickname.value);
    return onUpdate?.call(nickname) ?? Future.value(_profile(nickname.value));
  }

  @override
  Future<Profile> getMe() async => _profile('old_nick');

  @override
  Future<Profile> get(ProfileId id) async => _profile('old_nick');

  @override
  Future<String> getMyEmail() async => '';
}

void main() {
  late _FakeRepository repository;
  late int myProfileLoads;
  late String serverNickname;

  setUp(() {
    repository = _FakeRepository();
    myProfileLoads = 0;
    serverNickname = 'old_nick';
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repository),
        myProfileProvider.overrideWith((ref) async {
          myProfileLoads++;
          return _profile(serverNickname);
        }),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [Locale('ru'), Locale('en'), Locale('uk')],
        locale: Locale('ru'),
        home: ProfileScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> enterAndSave(WidgetTester tester, String nickname) async {
    await tester.enterText(find.byType(TextFormField), nickname);
    await tester.tap(find.text('Сохранить'));
    await tester.pump();
  }

  testWidgets('текущий ник в поле', (tester) async {
    await pump(tester);

    expect(find.widgetWithText(TextFormField, 'old_nick'), findsOneWidget);
  });

  testWidgets('недопустимый ник — ошибка под полем, на сервер не уходит', (tester) async {
    await pump(tester);

    await enterAndSave(tester, 'ab');
    await tester.pumpAndSettle();

    expect(find.text('Никнейм: 3–16 символов, латиница, цифры, _ и -'), findsOneWidget);
    expect(repository.updates, isEmpty);
  });

  testWidgets('успешная смена: ник уходит на сервер, профиль перечитан, сообщение', (tester) async {
    await pump(tester);
    expect(myProfileLoads, 1);

    serverNickname = 'new_nick';
    await enterAndSave(tester, '  new_nick ');
    await tester.pumpAndSettle();

    expect(repository.updates, ['new_nick']);
    expect(myProfileLoads, 2);
    expect(find.text('Профиль сохранён'), findsOneWidget);
  });

  testWidgets('во время запроса кнопка заблокирована', (tester) async {
    final pending = Completer<Profile>();
    repository.onUpdate = (_) => pending.future;
    await pump(tester);

    await enterAndSave(tester, 'new_nick');

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);

    pending.complete(_profile('new_nick'));
    await tester.pumpAndSettle();
  });

  testWidgets('ошибка сервера — показана, можно повторить', (tester) async {
    repository.onUpdate = (_) => Future.error(error_proto.ErrorObject(details: 'Nickname is not allowed'));
    await pump(tester);

    await enterAndSave(tester, 'bad_word');
    await tester.pumpAndSettle();

    expect(find.text('Nickname is not allowed'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNotNull);
    expect(myProfileLoads, 1);
  });
}
