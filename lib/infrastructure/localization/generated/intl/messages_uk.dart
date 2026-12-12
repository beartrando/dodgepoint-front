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
    "appTitle": MessageLookupByLibrary.simpleMessage("Хрестики-нулики"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Аватарка"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Немає"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Вийти в меню"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Матч скасовано"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Матч готовий, зачекайте мить.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage(
      "Матч: Хрестики-нулики",
    ),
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
    "gamePickWeapon": MessageLookupByLibrary.simpleMessage(
      "Тап по правому стіку / пробіл — взяти",
    ),
    "gamePlayers": m1,
    "gameRating": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Знову"),
    "gameWeaponPrimary": MessageLookupByLibrary.simpleMessage("основна"),
    "gameWeaponSecondary": MessageLookupByLibrary.simpleMessage("другорядна"),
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
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Подвійний"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Лазер"),
    "weaponRing": MessageLookupByLibrary.simpleMessage("Кільце"),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Ракетний залп"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Одиночний"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Спіраль"),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Віяло"),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Потрійний"),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Хвиля"),
    "winner": MessageLookupByLibrary.simpleMessage("Переможець:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Ви програли!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Ви перемогли!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Ваш хід"),
  };
}
