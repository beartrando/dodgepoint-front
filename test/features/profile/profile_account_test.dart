import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:front/app_game.dart';
import 'package:front/infrastructure/app/privacy_policy.dart';
import 'package:front/infrastructure/auth/api/auth_client.dart';
import 'package:front/infrastructure/auth/auth_service.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/auth/token_storage.dart';
import 'package:front/infrastructure/device/device_service.dart';
import 'package:front/infrastructure/device/providers/device_id_provider.dart';
import 'package:front/infrastructure/http/clients/http_client.dart';
import 'package:front/infrastructure/http/config/http_config.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/storage/secure_storage.dart';

/// Профиль: копирование ID (TASK-83) и удаление аккаунта (TASK-74.15).

const _id = '8f1c2a4e-1111-4222-8333-944455556666';

Profile _profile() => Profile(
      id: const ProfileId(_id),
      nickname: ProfileNickname('player_1'),
      level: const ProfileLevel(1),
      rating: const ProfileRating(1000),
      experience: const ProfileExperience(0),
      avatar: ProfileAvatar.preset(1),
    );

class _Repository implements ProfileRepository {
  @override
  Future<Profile> update({required ProfileNickname nickname, required String avatar, String? email}) async => _profile();
  @override
  Future<Profile> getMe() async => _profile();
  @override
  Future<Profile> get(ProfileId id) async => _profile();
  @override
  Future<String> getMyEmail() async => '';
}

class _NoStorage extends SecureStorage {
  @override
  Future<void> save(String key, String value) async {}
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> delete(String key) async {}
  @override
  Future<void> deleteAll() async {}
}

class _NoIds implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => throw UnimplementedError();
}

class _AuthService extends AuthService {
  _AuthService()
      : super(AuthClient(HttpClient(const HttpConfig(origin: 'http://x'))), TokenStorage(),
            DeviceService(deviceIdProvider: _NoIds(), storage: _NoStorage()));
  int deletes = 0;
  Object? error;

  @override
  Future<void> deleteAccount() async {
    deletes++;
    if (error != null) throw error!;
  }
}

void main() {
  late _AuthService auth;
  late List<Uri> opened;
  var opens = true;

  setUp(() {
    auth = _AuthService();
    opened = [];
    opens = true;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(_Repository()),
        myProfileProvider.overrideWith((ref) async => _profile()),
        authServiceProvider.overrideWithValue(auth),
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return opens;
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru'), Locale('en'), Locale('uk')],
        locale: const Locale('ru'),
        initialRoute: '/',
        routes: {
          '/': (context) => Scaffold(
                body: TextButton(onPressed: () => Navigator.of(context).pushNamed('/profile'), child: const Text('home')),
              ),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    ));
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  Future<void> tapDelete(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const ValueKey('accountDelete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('accountDelete')));
    await tester.pumpAndSettle();
  }

  testWidgets('TASK-83: кнопка рядом с ID копирует UUID игрока', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pump(tester);

    await tester.tap(find.byKey(const ValueKey('profileIdCopy')));
    await tester.pumpAndSettle();

    expect(copied, _id);
    expect(find.text('ID скопирован'), findsOneWidget);
  });

  testWidgets('удаление: подтверждение — отмена ничего не удаляет', (tester) async {
    await pump(tester);
    await tapDelete(tester);

    expect(find.text('Удалить аккаунт?'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();

    expect(auth.deletes, 0);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('удаление подтверждено — аккаунт удалён, возврат на главный экран, сообщение', (tester) async {
    await pump(tester);
    await tapDelete(tester);

    await tester.tap(find.byKey(const ValueKey('accountDeleteConfirm')));
    await tester.pumpAndSettle();

    expect(auth.deletes, 1);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.text('Аккаунт удалён'), findsOneWidget);
  });

  testWidgets('ошибка сервера — остаёмся в профиле, ошибка показана', (tester) async {
    auth.error = Exception('Service unavailable');
    await pump(tester);
    await tapDelete(tester);

    await tester.tap(find.byKey(const ValueKey('accountDeleteConfirm')));
    await tester.pumpAndSettle();

    expect(auth.deletes, 1);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.textContaining('Service unavailable'), findsOneWidget);
  });

  testWidgets('политика конфиденциальности открывается на языке приложения (TASK-74.2)', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('privacyPolicy')));
    await tester.tap(find.byKey(const ValueKey('privacyPolicy')));
    await tester.pump();

    expect(opened, [privacyPolicyUri('ru')]);
    expect(find.text('Не удалось открыть страницу'), findsNothing);
  });

  testWidgets('политика не открылась — сообщение (TASK-74.2)', (tester) async {
    opens = false;
    await pump(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('privacyPolicy')));
    await tester.tap(find.byKey(const ValueKey('privacyPolicy')));
    await tester.pump();

    expect(find.text('Не удалось открыть страницу'), findsOneWidget);
  });

  test('адрес политики: игра и язык (TASK-74.2)', () {
    expect(privacyPolicyUri('ru', game: AppGame.spinSword).toString(),
        'https://beartrando.org/ru/privacy/?app=spin-sword-arena');
    expect(privacyPolicyUri('en', game: AppGame.spinSword).toString(),
        'https://beartrando.org/privacy/?app=spin-sword-arena');
    expect(privacyPolicyUri('ru', game: AppGame.shadowCommandos).toString(),
        'https://beartrando.org/ru/privacy/?app=shadowcommandoszone');
    expect(privacyPolicyUri('fr', game: AppGame.dodgepoint).toString(), 'https://beartrando.org/privacy/?app=dodgepoint');
  });
}
