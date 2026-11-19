# Контекст архитектурных подходов (Flutter/Dart)

> Документ описывает архитектурные подходы, извлечённые из примера проекта.
> Тема примера проекта игнорируется: все примеры и названия обобщены.
> Назначение: использовать как контекст для создания новых проектов на других темах.

## 1. Назначение и базовые принципы

Проект строится как **feature-first Flutter-приложение** с явным разделением на слои:

- **UI** отвечает только за отображение и пользовательский ввод.
- **Application/State** управляет состоянием экранов и сценариев.
- **Domain** содержит бизнес-сущности, value objects и репозитории-контракты.
- **Infrastructure** реализует технические детали: HTTP, storage, auth, device, proto/JSON.
- **Contracts** содержит сгенерированные контракты (protobuf и т.п.).

Базовые принципы:

1. Зависимости направлены внутрь: UI → application → domain → абстракции infrastructure.
2. Конкретные реализации infrastructure внедряются через providers.
3. Бизнес-инварианты проверяются в value objects, а не в UI.
4. Сетевой слой не знает о UI и доменных экранах.
5. Каждая фича изолирована и может развиваться независимо.
6. Конфигурация и секреты не хардкодятся, а приходят из env/secure storage.

## 2. Структура проекта

Базовая структура `lib/`:

```text
lib/
  main.dart
  app.dart
  router.dart
  theme.dart

  contracts/                 # сгенерированные контракты (proto и др.)
  domain/                    # доменные сущности и value objects
    <bounded_context>/
      entities/
      value_objects/
      repositories/
  features/                  # фичи приложения
    <feature>/
      application/           # notifiers, use cases уровня фичи
      infrastructure/        # api clients, storage фичи
      providers/             # riverpod providers фичи
      repositories/          # репозитории фичи
      ui/                    # экраны и виджеты
  infrastructure/            # общая техническая инфраструктура
    app/
    auth/
    device/
    error/
    http/
    localization/
    storage/
    websocket/
    voice/
  shared/                    # общие утилиты/виджеты, если нужны
```

Правила:

- Имя фичи — существительное в единственном числе или короткая предметная область: `profile`, `settings`, `items`.
- Внутри фичи подпапки создаются только по мере необходимости.
- Общие вещи не дублируются внутри фич: если используется в 2+ фичах, выносится в `infrastructure` или `shared`.
- Сгенерированный код (`contracts/proto`, `localization/generated`) не редактируется вручную.

## 3. Слои и зависимости

### 3.1. Infrastructure

Отвечает за:

- HTTP-клиенты и конфигурация;
- авторизацию и токены;
- secure storage / shared preferences;
- device id;
- websocket/voice;
- error reporting;
- localization storage.

Пример провайдера инфраструктуры:

```dart
final httpClientProvider = Provider<HttpClient>((ref) {
  return HttpClient(ref.watch(httpConfigProvider));
});
```

### 3.2. Domain

Содержит:

- сущности (`Profile`, `Item`);
- value objects (`ProfileId`, `Nickname`);
- repository interfaces/contracts, если они общие;
- доменные правила.

Value object должен защищать инварианты:

```dart
class Nickname {
  final String value;

  Nickname(String value) : value = value.trim() {
    if (this.value.isEmpty) {
      throw ArgumentError('Nickname cannot be empty');
    }
    if (this.value.length > 32) {
      throw ArgumentError('Nickname is too long');
    }
  }
}
```

### 3.3. Features

Фича объединяет:

- API client;
- repository;
- providers/state;
- UI.

Фича может зависеть от `domain` и `infrastructure`, но не от других фич напрямую, кроме общих providers.

## 4. Управление состоянием (Riverpod)

Используется `flutter_riverpod`. DI реализован через providers.

Основные типы:

- `Provider<T>` — сервисы, клиенты, репозитории.
- `FutureProvider<T>` — асинхронные данные.
- `StateNotifierProvider<Notifier, State>` — изменяемое состояние.
- `FutureProvider.family<T, Arg>` — параметризованные запросы.

Правила:

1. UI читает состояние через `ref.watch`, действия вызывает через `ref.read(...notifier)`.
2. Не создавать глобальные mutable singletons вне providers.
3. Сервисы создаются лениво через providers.
4. Ошибки из async providers обрабатываются в UI через `.when(data, loading, error)`.
5. Зависимости между providers выражаются через `ref.watch`.

Пример state notifier:

```dart
class SettingsNotifier extends StateNotifier<Settings> {
  final SettingsDomain _domain;

  SettingsNotifier(this._domain) : super(_domain.settings);

  void setSoundEnabled(bool value) {
    _domain.setSoundEnabled(SoundEnabled(value));
    state = _domain.settings;
  }
}
```

Пример provider:

```dart
final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>((ref) {
  return SettingsNotifier(ref.watch(settingsDomainProvider));
});
```

## 5. Сеть и API

### 5.1. HTTP-клиенты

Есть два уровня:

- `HttpClient` — базовый HTTP без авторизации.
- `AuthorizedHttpClient` — HTTP с bearer token и обработкой 401.

Паттерн:

```dart
class ItemClient {
  final AuthorizedHttpClient _http;

  ItemClient(this._http);

  Future<List<Item>> getAll(String profileId) async {
    final response = await _http.get('/items', query: {'profileId': profileId});
    final body = response.body != null ? jsonDecode(response.body!) : {};
    final items = body['items'] as List<dynamic>? ?? [];
    return items.map((e) => Item.fromJson(e)).toList();
  }
}
```

### 5.2. Конфигурация

`HttpConfig` строится из env:

- `GATEWAY_HOST`
- `GATEWAY_PORT`

Схема выбирается автоматически: `https` для 443, иначе `http`.

### 5.3. Авторизованный запрос

`AuthorizedHttpClient`:

1. Берёт access token из `AuthService`.
2. Добавляет `Authorization: Bearer <token>`.
3. При 401 или token expired:
   - очищает refresh token;
   - вызывает `ensureAccessToken`;
   - повторяет запрос один раз.

### 5.4. Proto/JSON контракты

Поддерживается два стиля:

1. JSON endpoints с ручным `jsonDecode`.
2. Protobuf JSON (`proto3 JSON`) через generated classes и converters.

Паттерн converter:

```dart
class ItemResponseConverter {
  static Item fromString(String? response) {
    if (response == null || response.isEmpty) {
      throw Exception('Empty response');
    }

    final proto = ItemResponse()..mergeFromProto3Json(jsonDecode(response));
    if (proto.hasItem()) return ItemConverter.fromProto(proto.item);
    if (proto.hasError()) throw proto.error;
    throw Exception('Empty response');
  }
}
```

Правило: конвертация proto ↔ domain выносится в `infrastructure/proto/converters`, UI и фичи не работают с proto напрямую.

## 6. Авторизация, storage и device

### 6.1. Auth flow

Используется анонимная авторизация по device id:

1. При старте вызывается `authService.getOrCreateAccessToken()`.
2. Если токена нет, получается device id.
3. Выполняется `anonymousSignIn(deviceId)`.
4. Возвращённые access/refresh tokens сохраняются.
5. `ensureAccessToken()` проверяет access token и при необходимости обновляет через refresh token.

### 6.2. Token storage

`TokenStorage extends SecureStorage`:

- хранит access/refresh token в secure storage;
- кэширует в памяти;
- предоставляет `saveAuthObject`, `readAccessToken`, `readRefreshToken`, `clearTokens`.

### 6.3. Обычное хранение

- `SharedPreferences` для настроек и простых значений.
- `FlutterSecureStorage` для токенов и чувствительных данных.

Паттерн storage:

```dart
class SettingsStorage {
  final SharedPreferences _preferences;

  Future<Settings> load() async { ... }
  Future<void> save(Settings settings) async { ... }
}
```

### 6.4. Device ID

Платформо-зависимый provider создаётся через factory:

- Android: `androidInfo.id`
- iOS: `identifierForVendor`
- Web: UUID

`DeviceService` сначала ищет сохранённый id в storage, иначе создаёт и сохраняет.

## 7. Доменные модели и value objects

Рекомендуемый подход:

- Сущность содержит id и изменяемые поля.
- Value objects инкапсулируют валидацию и равенство.
- Бизнес-операции выражаются методами сущности/домена, а не в UI.

Пример:

```dart
class Item {
  final ItemId id;
  ItemName name;
  ItemQuantity quantity;

  void rename(ItemName newName) {
    name = newName;
  }
}
```

## 8. Модуль фичи (шаблон)

Минимальный набор для новой фичи `items`:

```text
lib/features/items/
  infrastructure/
    api/
      item_client.dart
      item_client_provider.dart
  repositories/
    item_repository.dart
    item_repository_provider.dart
  providers/
    item_provider.dart
  ui/
    items_screen.dart
```

### 8.1. Client

```dart
class ItemClient {
  final AuthorizedHttpClient _http;

  ItemClient(this._http);

  Future<Item> get(String id) async { ... }
  Future<void> create({...}) async { ... }
}
```

### 8.2. Repository

```dart
class ItemRepository {
  final ItemClient _client;

  ItemRepository(this._client);

  Future<Item> get(String id) => _client.get(id);
}
```

### 8.3. Provider

```dart
final itemProvider = FutureProvider.family<Item, String>((ref, id) async {
  final repository = ref.watch(itemRepositoryProvider);
  return repository.get(id);
});
```

### 8.4. UI

```dart
class ItemsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemsProvider);

    return itemsAsync.when(
      data: (items) => ...,
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('Error: $e'),
    );
  }
}
```

## 9. UI, навигация, локализация и тема

### 9.1. App bootstrap

`main.dart`:

- настраивает error handlers;
- инициализирует Flutter bindings;
- загружает env;
- инициализирует Firebase (если платформа поддерживает);
- создаёт `ProviderContainer` с overrides;
- получает/создаёт access token;
- запускает app;
- после запуска проверяет обновления.

### 9.2. MaterialApp

`app.dart`:

- locale из `localeProvider`;
- theme из `theme.dart`;
- routes из `router.dart`;
- localization delegates.

### 9.3. Навигация

Используется простая карта маршрутов:

```dart
final appRouter = <String, WidgetBuilder>{
  '/': (context) => const HomeScreen(),
  '/items': (context) => const ItemsScreen(),
};
```

Для сложных сценариев можно заменить на декларативный router, но базовый подход — `MaterialApp.routes`.

### 9.4. Локализация

- Используется `flutter_intl`.
- ARB-файлы: `lib/infrastructure/localization/translations/intl_*.arb`.
- Сгенерированный код: `lib/infrastructure/localization/generated/l10n.dart`.
- Доступ в UI: `S.of(context).key`.
- Хранение выбранной локали: secure storage.
- Переключение локали: сохранить код и invalidate `localeProvider`.

### 9.5. Тема

Тема вынесена в `theme.dart` и подключается в `MaterialApp.theme`. Для нового проекта можно сохранить структуру, но изменить цвета/тексты.

## 10. Конфигурация и окружения

### 10.1. Env files

- `.env` — базовые значения.
- `env/.env` — общие значения.
- `env/.env.dev`, `env/.env.uat`, `env/.env.prod` — переопределения.
- `make env-generate` генерирует `.env`, `.env.dev`, `.env.uat`, `.env.prod`.

### 10.2. AppConfig

`AppConfig.fromEnv` читает:

- `ENV`
- `MOVE_TIMEOUT`

### 10.3. Environment enum

`Environment { dev, staging, prod }` определяется по `ENV`.

### 10.4. Compile-time values

Версия приложения передаётся через `--dart-define=APP_VERSION=...`.

## 11. CI/CD и релизы

Базовый pipeline (GitHub Actions):

1. Определить версию по git tags.
2. Bump version по ветке:
   - dev → patch;
   - uat → minor;
   - prod → major.
3. Сгенерировать env files (`make env-generate`).
4. Установить Flutter и зависимости.
5. Сгенерировать protobuf (`protoc`).
6. Собрать appbundle.
7. Загрузить в Google Play (internal/production).

Правила:

- Секреты хранятся в GitHub Secrets.
- `google-services.json` создаётся в CI из secret.
- Keystore декодируется из base64.
- Proto-репозиторий чекаутится отдельно.

## 12. Обработка ошибок и логирование

### 12.1. Error reporter

Абстракция `ErrorReporter`:

- `fatal(error, stack)`
- `report(error, stack)`

Реализация для Firebase Crashlytics используется на поддерживаемых платформах.

### 12.2. Логирование

Используется `logger`. Логи пишутся в key points:

- HTTP errors;
- auth refresh;
- websocket lifecycle;
- update checks.

### 12.3. Global handlers

В `main.dart`:

- `FlutterError.onError`
- `PlatformDispatcher.instance.onError`
- `runZonedGuarded`

Это позволяет не терять необработанные ошибки.

## 13. Соглашения по коду

- Файлы: `snake_case.dart`.
- Классы: `PascalCase`.
- Переменные/функции: `camelCase`.
- Providers: суффикс `Provider`: `itemProvider`, `itemClientProvider`.
- Notifiers: суффикс `Notifier`.
- Clients: суффикс `Client`.
- Repositories: суффикс `Repository`.
- Value objects: имя сущности + смысл: `ItemId`, `ItemName`.
- Не редактировать generated-код.
- Логику валидации держать в value objects/domain, не в UI.
- Сетевые ошибки конвертировать в доменные/прикладные исключения на границе client/repository.

## 14. Чек-лист добавления новой фичи

1. Создать папку `lib/features/<feature>`.
2. Добавить client + provider.
3. Добавить repository + provider (если нужен).
4. Добавить providers/state.
5. Добавить UI screen/widget.
6. Добавить маршрут в `router.dart`.
7. Добавить локализованные строки в ARB.
8. Добавить доменные сущности/value objects при необходимости.
9. Добавить конвертеры proto/JSON при необходимости.
10. Проверить `flutter analyze` и сборку.

## 15. Шаблон стартовой структуры

```text
lib/
  main.dart
  app.dart
  router.dart
  theme.dart
  contracts/
  domain/
    settings/
      value_objects/
  features/
    settings/
      application/
      infrastructure/
      providers/
      ui/
  infrastructure/
    app/
    auth/
    device/
    error/
    http/
      clients/
      config/
      models/
      providers/
    localization/
      generated/
      translations/
    storage/
```

## 16. Что адаптировать под новую тему

При создании проекта на другой теме сохраняются:

- структура слоёв;
- Riverpod DI;
- HTTP/auth/storage/device паттерны;
- env/CI pipeline;
- localization workflow.

Меняются:

- доменные сущности и value objects;
- набор фич;
- API endpoints;
- UI/тема/строки;
- proto-контракты.

---

Этот контекст можно использовать как базовый промпт/гайд для AI-агента при генерации нового Flutter-проекта.
