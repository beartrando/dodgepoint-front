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

  static String m0(error) => "Помилка: ${error}";

  static String m1(count) => "Гравців: ${count}";

  static String m2(experience) => "Досвід: ${experience}";

  static String m3(id) => "ID: ${id}";

  static String m4(level) => "Рівень: ${level}";

  static String m5(nickname) => "Нікнейм: ${nickname}";

  static String m6(rating) => "Рейтинг: ${rating}";

  static String m7(seconds) => "(${seconds} с)";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Аватарка"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Немає"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Вийти в меню"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Матч скасовано"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Матч готовий, зачекайте мить.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Матч: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер не відповідає. Спробуйте ще раз",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Скасовано"),
    "close": MessageLookupByLibrary.simpleMessage("Закрити"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "З\'єднання із сервером втрачено",
    ),
    "draw": MessageLookupByLibrary.simpleMessage("Нічия"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Редагувати профіль"),
    "effects": MessageLookupByLibrary.simpleMessage("Ефекти"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Введіть коректний email",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email для Gravatar"),
    "error": m0,
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("До лобі"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Ви вибули"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Гру закінчено"),
    "gamePlayers": m1,
    "gameRating": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Знову"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — зброя зміниться",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Завантаження..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Не вдалося завантажити мову. Спробуйте ще раз пізніше.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Матч завершено"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 символів: латиниця, цифри, _ і -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Нікнейм: 3–16 символів, латиниця, цифри, _ і -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Нікнейм"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Хід суперника"),
    "play": MessageLookupByLibrary.simpleMessage("Грати"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Зіграти ще"),
    "playNoBots": MessageLookupByLibrary.simpleMessage("Без ботів"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Тренування"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Грати з ШІ"),
    "profile": MessageLookupByLibrary.simpleMessage("Профіль"),
    "profileExperience": m2,
    "profileId": m3,
    "profileLevel": m4,
    "profileNickname": m5,
    "profileRating": m6,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Профіль збережено"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Вибив"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Поки немає даних"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Влучив"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Отримав"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("вибув"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Гравець"),
    "save": MessageLookupByLibrary.simpleMessage("Зберегти"),
    "secondsRemaining": m7,
    "settings": MessageLookupByLibrary.simpleMessage("Налаштування"),
    "sound": MessageLookupByLibrary.simpleMessage("Звук"),
    "versus": MessageLookupByLibrary.simpleMessage("проти"),
    "vibration": MessageLookupByLibrary.simpleMessage("Вібрація"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Хрест"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Вперед, назад і в обидва боки",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Подвійний"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Два паралельні снаряди",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Лазер"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Промінь наскрізь — б’є всіх на лінії",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Ракетний залп"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Самонавідні ракети",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Одиночний"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Один снаряд прямо в ціль",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Спіраль"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряди розходяться спіраллю",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Віяло"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Віяло з п’яти снарядів",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Потрійний"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Три снаряди вузьким віялом",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Хвиля"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряди летять хвилею",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Переможець:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Ви програли!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Ви перемогли!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Ваш хід"),
  };
}
