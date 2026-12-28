# Google Play — создание и публикация dodgepoint (чеклист)


создадим keystore

rm keys/googlePlay/spinswordarena-game-key.jks

keytool -genkeypair -v \
-keystore keys/googlePlay/spinswordarena-game-key.jks \
-keyalg RSA \
-keysize 2048 \
-validity 10000 \
-alias game-key

keytool -list -v \
-keystore keys/googlePlay/spinswordarena-game-key.jks \
-alias game-key





1. Открой Firebase Console
   Firebase Console
https://console.firebase.google.com/?utm_source=chatgpt.com
1. Создай Firebase-проект Dodgepoint.
2. Открой Project settings → General.
3. В разделе Your apps найди Android-приложение.
4. Если его ещё нет — нажми Add app → Android.

положить  содержимое сюда keys/googlePlay/spinswordarena-google-play-key.json









создаем проект на гуглклауд
https://console.cloud.google.com/projectcreate?utm_source=chatgpt.com
на организацию 994561308649
(todo автоматизировать на терраформ)

создаем сервис аккаунт на гуглклауд
https://console.cloud.google.com/iam-admin/serviceaccounts/create?project=dodgepoint&supportedpurview=project








## 1. 🖱 Создание приложения

1. Play Console → **Create app**:
    - App name: `Dodgepoint` (или актуальное название);
    - Package: **`org.beartrando.dodgepoint`** (зафиксирован в `android/app/build.gradle.kts` и CI deploy.yml — не меняется);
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
  Он понадобится для GitHub Secret <APP>_GOOGLE_PLAY_SERVICE_ACCOUNT
  (DODGEPOINT_… / SPINSWORDARENA_…).

Положить файл в secret/keys/googlePlay/<app>-google-play-key.json
(<app> — dodgepoint, spinswordarena или shadowcommandoszone).

Секреты сборки — в GitHub environments dev, uat, prod репозитория фронта (значения
продублированы). Ставит их secret/set_secrets_for_front_services.pl из файлов:
- keys/github/gh_pat.txt — GH_PAT (общий);
- keys/googlePlay/<app>-google-play-key.json — <APP>_GOOGLE_PLAY_SERVICE_ACCOUNT;
- keys/googlePlay/<app>-game-key.jks — <APP>_ANDROID_KEYSTORE_BASE64;
- keys/googlePlay/<app>-keystore.properties (storePassword, keyPassword, keyAlias) —
  <APP>_ANDROID_STORE_PASSWORD, <APP>_ANDROID_KEY_PASSWORD, <APP>_ANDROID_KEY_ALIAS.

Сборка: .github/workflows/deploy.yml на пуш в dev / uat / prod ставит общую версию
(тег vX.Y.Z) и вызывает build.yml для dodgepoint, spinswordarena и shadowcommandoszone, независимо.
dev → internal, uat → alpha (закрытое тестирование), prod → production.

Теперь добавляем Service Account в Google Play Console, чтобы он получил право публиковать Dodgepoint.
1. Открой управление пользователями
   https://play.google.com/console/?utm_source=chatgpt.com
   Google Play Console → Manage accounts - Users and permissions

3. Настрой доступ
   В разделе App permissions выбери приложение Dodgepoint.

Выдай разрешение:
- Release apps to testing tracks — для Internal и Closed testing.
- Release to production — если CI будет публиковать Production.
  Сохрани приглашение.





Включаем API
Открой ссылку из ошибки:

Enable Google Play Android Developer API
https://console.developers.google.com/apis/api/androidpublisher.googleapis.com/overview?project=spin-sword-arena-517823&utm_source=chatgpt.com
