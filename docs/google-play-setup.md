# Google Play — создание и публикация dodgepoint (чеклист)

Чеклист первоначального настройки приложения в Play Console и подключения CD.
Автоматизированные шаги выполняются CLI `tools/play-publish` (см.
`infra/tools/play-publish/README.md`); всё, что помечено 🖱, — ручные шаги.

Почему ручные: Google Play Developer API v3 **не умеет создавать приложение** —
API работает только с уже существующим package (verified: в API нет метода
create application). Также API не закрывает формы App content (content rating,
target audience и подобные).

## 0. Предпосылки

- 🖱 Аккаунт разработчика Google Play (play.google.com/console), оплачен ($25
  разово), с верифицированным аккаунтом.
- ⚠️ **Тип аккаунта**: для *personal* аккаунта новые приложения обязаны пройти
  closed testing (12 тестеров × 14 дней) перед выходом в production. Для
  *organization* аккаунта это требование не действует. Стратегия треков проекта:
  `internal → closed testing → production`.
- Ключ service account уже существует:
  `secret/keys/googlePlay/google-play-key.json`
  (service account `tictactoy-deploy@project-fa6c9779-dcad-4e55-a85.iam.gserviceaccount.com` —
  старое имя из проекта tic-tac-toe, менять не обязательно).

## 1. 🖱 Создание приложения

1. Play Console → **Create app**:
   - App name: `Dodgepoint` (или актуальное название);
   - Package: **`org.beartrando.dodgepoint`** (зафиксирован в
     `android/app/build.gradle.kts`, в CI deploy.yml и firebase_options — не
     меняется);
   - Free / Paid: **Free**;
   - Default language: `en-US`.
2. Поставить галочки утверждений (контент для детей, соответствие законам и т.п.).

## 2. 🖱 Доступ service account

Play Console → **Users and permissions → Invite user**:

- email: `tictactoy-deploy@project-fa6c9779-dcad-4e55-a85.iam.gserviceaccount.com`
- роль: **Release manager** (выпуск на все треки), при желании — View app
  information.

Без этого шага все API-вызовы будут отдавать `404 Package not found`
(API не различает «нет приложения» и «нет доступа»).

## 3. Store listing

Вариант A (автоматизация): положить ассеты в каталог метаданных и выполнить

```bash
make play-listing-sync dir=<каталог>       # из корня монорепо
```

Структура каталога — в `tools/play-publish/README.md`.

Вариант B (руками): Play Console → Store listing → тексты + картинки.

Минимум для запуска:

| ассет | размер |
|---|---|
| Иконка | 512×512 PNG |
| Feature graphic | 1024×500 PNG |
| Скриншоты (phone) | ≥ 2 шт., 16:9 или 9:16 |
| Title / short / full description | ≤ 50 / ≤ 80 / ≤ 4000 символов |

## 4. 🖱 App content (обязательно до production)

В Play Console раздел **App content** (формы должны быть заполнены и
«подписаны» Submit):

- [ ] **Privacy policy** — URL (обязателен уже для closed testing);
- [ ] **Data safety** — декларация собираемых данных (API умеет писать через
      `applications.dataSafety`, но заполнять проще в консоли);
- [ ] **Content rating** — анкета IARC, классификация по возрасту;
- [ ] **Target audience** — возрастная аудитория;
- [ ] **App access** — тестовый логин/пароль для модераторов (если есть вход);
- [ ] **Ads declaration** — показывает ли приложение рекламу;
- [ ] **Store listing rating** — подтверждение.

Статус всех форм виден в **App content → Summary**; до закрытия всех пунктов
production-релиз не пройдёт.

## 5. Первый релиз (руками, internal testing)

1. Play Console → Testing → **Internal testing** → New release → загрузить AAB
   (собранный CI или локально `flutter build appbundle --release`).
2. Пройти валидации консоли (подпись, формы).
3. Запуск релиза.

После этого проверить доступ API:

```bash
make play-status     # ожидается: треки/релизы, без «Package not found»
```

## 6. CD (автоматизация релизов)

Настроено в `services/front/.github/workflows/deploy.yml`:

- push в `uat` → сборка AAB → загрузка в трек **internal** + release notes;
- push в `prod` → сборка AAB → загрузка в трек **production**;
- после загрузки — верификация `play-publish release-wait`: job падает, если
  Play отклонил релиз (halted) или не принял его за отведённое время.

Секреты GitHub (раскатывает `secret/set_secrets_for_front_services.pl`):
`GOOGLE_PLAY_SERVICE_ACCOUNT`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
`ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`, `GOOGLE_SERVICES_JSON`, `GH_PAT`.

⚠️ Скрипт `secret/set_secrets_for_front_services.pl` пока нацелен на старое
репо `beartrando/tic-tac-toe-front` — перед прогоном заменить на
`beartrando/dodgepoint-front`.

## 7. Closed testing (для personal аккаунта)

1. Состав тестеров (ровно 12 и больше, email) — файлом и CLI:

   ```bash
   make play-testers-sync track=closed file=testers.txt
   # или руками: Play Console → Testing → Closed testing → Testers
   ```

2. Продвигать релизы: internal → closed (promote в консоли или через CLI).
3. 14 дней подряд с ≥12 активными тестерами — потом становится доступен
   выход в production (период контролируется в Play Console → Closed testing).

## 8. Production

1. Все формы App content закрыты (п.4), пройден closed testing (если нужен).
2. Релиз продвигается по трекам: internal → closed → production (промоуты — в
   консоли; CI сам грузит uat→internal и prod→production).
3. Рекомендуется staged rollout (например, 10% → 100%) — настраивается в
   продвижении релиза, статус виден через `make play-status`.

## Быстрые команды

```bash
make play-build            # собрать CLI
make play-status           # что сейчас в Play
make play-release-wait track=internal [version-code=N] [timeout=600]
make play-listing-sync dir=...
make play-testers-sync track=closed file=testers.txt
```
