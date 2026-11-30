# Google Play — создание и публикация dodgepoint (чеклист)


создадим keystore

rm keys/googlePlay/game-key.jks

keytool -genkeypair -v \
-keystore keys/googlePlay/game-key.jks \
-keyalg RSA \
-keysize 2048 \
-validity 10000 \
-alias game-key

keytool -list -v \
-keystore keys/googlePlay/game-key.jks \
-alias game-key





1. Открой Firebase Console
   Firebase Console
https://console.firebase.google.com/?utm_source=chatgpt.com
1. Выбери Firebase-проект Dodgepoint.
2. Открой Project settings → General.
3. В разделе Your apps найди Android-приложение.
4. Если его ещё нет — нажми Add app → Android.










создаем проект на гуглклауд
https://console.cloud.google.com/projectcreate?utm_source=chatgpt.com
на организацию 994561308649
(todo автоматизировать на терраформ)

создаем сервис аккаунт на гуглклауд
https://console.cloud.google.com/iam-admin/serviceaccounts/create?project=dodgepoint&supportedpurview=project








## 1. 🖱 Создание приложения

1. Play Console → **Create app**:
    - App name: `Dodgepoint` (или актуальное название);
    - Package: **`org.beartrando.dodgepoint`** (зафиксирован в `android/app/build.gradle.kts`, в CI deploy.yml и firebase_options — не меняется);
    - Free / Paid: **Free**;
    - Default language: `en-US`.
2. Поставить галочки утверждений (контент для детей, соответствие законам и т.п.).

## 2. 🧪 Internal testing (внутреннее тестирование)

1. Play Console → Dodgepoint → **Test and release → Testing → Internal testing**.
2. Создать тестовый трек **Internal testing**, если он ещё не создан.
3. Создать список тестеров (email list) либо использовать существующий.
4. Добавить существующую группу тестеров:
    - выбрать существующий список тестеров;
    - убедиться, что все необходимые email добавлены в группу.
5. Создать релиз Internal testing.
6. Загрузить первый `.aab` (можно будет сделать через CI).
7. Сохранить релиз и запустить rollout на Internal testing.
8. Скопировать ссылку для тестирования и проверить доступ тестеров к приложению.




Google Play — создание Service Account для CI/CD Dodgepoint

1. Создание Service Account в Google Cloud

Открыть Google Cloud Service Accounts.


делаем json ключ

https://console.cloud.google.com/iam-admin/serviceaccounts?utm_source=chatgpt.com
Убедись, что выбран проект Dodgepoint.

Найди dodgepoint-ci и нажми на него.
2. Создай ключ
1. Перейди во вкладку Keys.
2. Нажми Add key.
3. Выбери Create new key.
4. Выбери формат JSON.
5. Нажми Create.


3. Сохрани файл
   Google автоматически скачает JSON-файл.

Важно:
- Не переименовывай и не редактируй его.
- Не добавляй в Git.
- Не отправляй его в открытые чаты.
  Он понадобится для GitHub Secret:

GOOGLE_PLAY_SERVICE_ACCOUNT

положить  содержимое сюда secret/keys/googlePlay/google-play-key.json

Теперь добавляем Service Account в Google Play Console, чтобы он получил право публиковать Dodgepoint.
1. Открой управление пользователями
   Google Play Console → Users and permissions
   https://play.google.com/console/?utm_source=chatgpt.com

3. Настрой доступ
   В разделе App permissions выбери приложение Dodgepoint.

Выдай разрешение:
- Release apps to testing tracks — для Internal и Closed testing.
- Release to production — если CI будет публиковать Production.
  Сохрани приглашение.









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
