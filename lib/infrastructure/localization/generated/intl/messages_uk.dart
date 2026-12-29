// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a uk locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'uk';

  static String m0(players, size) => "Учасників: ${players} · місць: ${size}";

  static String m1(name) => "Переможець: ${name}";

  static String m2(count) => "Життя: +${count}";

  static String m3(count) => "+${count} шкода снаряда, назавжди";

  static String m4(error) => "Помилка: ${error}";

  static String m5(count) => "Гравців: ${count}";

  static String m6(minutes, seconds) => "${minutes} хв ${seconds} с";

  static String m7(count) => "Учасників: ${count}";

  static String m8(experience) => "Досвід: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Рівень: ${level}";

  static String m11(nickname) => "Нікнейм: ${nickname}";

  static String m12(rating) => "Рейтинг: ${rating}";

  static String m13(seconds) => "(${seconds} с)";

  static String m14(eliminations) => "Найкращий бій: ${eliminations} вибивань";

  static String m15(button) =>
      "Набери кілька повних рядів — з’явиться кнопка «${button}»";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Видалити акаунт"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Скасувати"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Видалити"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Буде видалено вхід у гру з цього пристрою та email. Ігровий профіль (нік, рейтинг, історія боїв) залишиться, але більше не буде пов’язаний з вами. Скасувати неможливо.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Видалити акаунт?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Акаунт видалено"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Ріст"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Ти стаєш більшим на час",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Руки й мечі вдвічі сильніші на час",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Не отримуєш шкоди на час",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Обертання"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Руки й мечі крутяться швидше на час",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Аватарка"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Немає"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Вийти в меню"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Вашу базу зруйновано",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Матч скасовано"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Приєднатися"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Бій закінчився або в ньому немає місць",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage("Зараз боїв немає"),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Приватні бої",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Бої"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Матч готовий, зачекайте мить.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Матч: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер не відповідає. Спробуйте ще раз",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Дивитися"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Вибух"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряди вдвічі більші на 10 с",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Ривок"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Швидше бігаєш, навіть спиною вперед",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Швидкість атаки"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Зброя б’є частіше",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Швидкість"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Удари частіші на 10 %, до загибелі",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Серце"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Невидимість"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Тебе не видно, доки не вдариш",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Магніт"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Притягує бонуси до тебе на час",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Мультиатака"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 снаряд у пострілі на 10 с",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Чуття"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Бачиш усіх поруч, навіть за спиною",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Щит"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Броня ширша на час",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Рятує від одного удару",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Швидкість"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Швидше бігаєш на час",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Капкан"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Хто наступить — стоїть 2 секунди",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Бонус"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("Невідомий бонус"),
    "bonusView": MessageLookupByLibrary.simpleMessage("Кут огляду"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage("На час бачиш ширше"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Посилення"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Скасовано"),
    "close": MessageLookupByLibrary.simpleMessage("Закрити"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "З\'єднання із сервером втрачено",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Надсилати звіти про збої",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Гравець"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Бій"),
    "draw": MessageLookupByLibrary.simpleMessage("Нічия"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Редагувати профіль"),
    "effects": MessageLookupByLibrary.simpleMessage("Ефекти"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Введіть коректний email",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email для Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Дожив до кінця",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Відключився"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Вибув"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Бездіяв"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("У бою"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Вийшов"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Не підключився"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("До лобі"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — підбереш",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Ви вибули"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Гру закінчено"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Знову"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Апгрейд"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — зброя зміниться",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Завдав"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Вибив"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Боїв поки немає"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Отримав"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Історія боїв"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage(
      "Горизонтальний екран",
    ),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Не вдалося відкрити сторінку",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Завантаження..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Не вдалося завантажити мову. Спробуйте ще раз пізніше.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Матч завершено"),
    "music": MessageLookupByLibrary.simpleMessage("Музика"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Адаптивна"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Тиша"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Статична"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Підключитися до наступного бою?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Чекаємо на наступний бій…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 символів: латиниця, цифри, _ і -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Нікнейм: 3–16 символів, латиниця, цифри, _ і -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Нікнейм"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Немає інтернету, пробуємо під’єднатися",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Хід суперника"),
    "play": MessageLookupByLibrary.simpleMessage("Грати"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Зіграти ще"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Тренування"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Грати з ШІ"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 меч"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 папір"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 камінь"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 ножиці"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Політика конфіденційності",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профіль"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID скопійовано"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Скопіювати ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Профіль збережено"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Вибив"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Поки немає даних"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Влучив"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Отримав"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("вибув"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Гравець"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Відновлюємо зв’язок…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Повторити"),
    "save": MessageLookupByLibrary.simpleMessage("Зберегти"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Сервер буде скоро перезавантажено",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер недоступний, пробуємо під’єднатися",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Налаштування"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Удвічі сильніші за камінь, ножиці та папір",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Папір"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Сильніший за камінь, слабший за ножиці",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Камінь"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Сильніший за ножиці, слабший за папір",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Ножиці"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Сильніші за папір, слабші за камінь",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Боїв"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Вибивань"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Влучань завдав"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Влучань отримав"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Дожив до кінця"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Статистика"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Перемогла інша команда",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Ваша команда перемогла!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Навчання"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Збирай лутбокси: у них камені, ножиці та папір",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Веди пальцем ліворуч унизу, щоб рухатися",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Пропустити навчання"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Фіолетові руки сильніші — тікай",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Перемагає той, хто першим збере потрібну кількість мечів",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Зелені руки слабші за твої — бий їх",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("проти"),
    "vibration": MessageLookupByLibrary.simpleMessage("Вібрація"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Автокамера: лідер і випадкові гравці",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Наступний гравець"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Попередній гравець"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Очима гравця, з тінями",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("Бій недоступний"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Лазер"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Промінь наскрізь — б’є всіх на лінії",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Одиночний"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Один снаряд прямо в ціль",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Спіраль"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряд летить по спіралі",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Мечі"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Мечі обертаються навколо тебе; правий стік — де вони повільніші",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Хвиля"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряд летить хвилею",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Переможець:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Ви програли!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Ви перемогли!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Ваш хід"),
  };
}
