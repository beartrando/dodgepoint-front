import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

const _hash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const _gravatar = 'gravatar:$_hash';

/// Сохранение формы с уже подключённым Gravatar.
Profile _profile({String avatar = _gravatar}) => Profile(
  id: const ProfileId('p1'),
  nickname: ProfileNickname('old_nick'),
  level: const ProfileLevel(1),
  rating: const ProfileRating(1000),
  experience: const ProfileExperience(0),
  avatar: ProfileAvatar(avatar),
);

class _FakeRepository implements ProfileRepository {
  final List<(String avatar, String? email)> updates = [];

  /// Email из auth; null — auth отвечает ошибкой.
  String? myEmail = 'user@example.com';

  @override
  Future<Profile> update({
    required ProfileNickname nickname,
    required String avatar,
    String? email,
  }) async {
    updates.add((avatar, email));
    // Сервер превращает запрос `gravatar` в `gravatar:<hash>` по email.
    final saved = avatar == ProfileAvatar.gravatarRequest ? _gravatar : avatar;
    return _profile(avatar: saved.isEmpty ? 'preset:1' : saved);
  }

  @override
  Future<Profile> getMe() async => _profile();

  @override
  Future<Profile> get(ProfileId id) async => _profile();

  @override
  Future<String> getMyEmail() async {
    final email = myEmail;
    if (email == null) throw Exception('auth is down');
    return email;
  }
}

void main() {
  late _FakeRepository repository;

  setUp(() => repository = _FakeRepository());

  Future<void> pump(WidgetTester tester, {String avatar = _gravatar}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
          myProfileProvider.overrideWith((ref) async => _profile(avatar: avatar)),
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
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Сохранить'));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('Gravatar + сохранение без правок: email берётся из auth', (
    tester,
  ) async {
    await pump(tester);

    await save(tester);

    expect(repository.updates, [('gravatar', 'user@example.com')]);
    expect(find.text('Профиль сохранён'), findsOneWidget);
  });

  testWidgets('Gravatar + auth недоступен: уходит текущий хеш, без ошибки', (
    tester,
  ) async {
    repository.myEmail = null;
    await pump(tester);

    await save(tester);

    expect(repository.updates, [(_gravatar, null)]);
    expect(find.text('Профиль сохранён'), findsOneWidget);
  });

  testWidgets('Gravatar + auth вернул пустой email: уходит текущий хеш', (
    tester,
  ) async {
    repository.myEmail = '';
    await pump(tester);

    await save(tester);

    expect(repository.updates, [(_gravatar, null)]);
    expect(find.text('Профиль сохранён'), findsOneWidget);
  });

  testWidgets('пресет уходит без email', (tester) async {
    await pump(tester, avatar: 'preset:2');

    await save(tester);

    expect(repository.updates, [('preset:2', null)]);
  });
}
