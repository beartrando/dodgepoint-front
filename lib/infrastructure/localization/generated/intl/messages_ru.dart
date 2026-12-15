// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(error) => "Ошибка: ${error}";

  static String m1(count) => "Игроков: ${count}";

  static String m2(experience) => "Опыт: ${experience}";

  static String m3(id) => "ID: ${id}";

  static String m4(level) => "Уровень: ${level}";

  static String m5(nickname) => "Никнейм: ${nickname}";

  static String m6(rating) => "Рейтинг: ${rating}";

  static String m7(seconds) => "(${seconds} с)";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Аватарка"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Нет"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Выйти в меню"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Матч отменён"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Матч готов, подождите секунду.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Матч: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер не отвечает. Попробуйте ещё раз",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Отменено"),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Соединение с сервером потеряно",
    ),
    "draw": MessageLookupByLibrary.simpleMessage("Ничья"),
    "editProfile": MessageLookupByLibrary.simpleMessage(
      "Редактировать профиль",
    ),
    "effects": MessageLookupByLibrary.simpleMessage("Эффекты"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный email",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email для Gravatar"),
    "error": m0,
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("В лобби"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Вы выбыли"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Игра окончена"),
    "gamePlayers": m1,
    "gameRating": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Заново"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — оружие сменится",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Загрузка..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить язык. Попробуйте ещё раз позже.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Матч завершён"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 символов: латиница, цифры, _ и -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Никнейм: 3–16 символов, латиница, цифры, _ и -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Никнейм"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Ход соперника"),
    "play": MessageLookupByLibrary.simpleMessage("Играть"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Играть ещё"),
    "playNoBots": MessageLookupByLibrary.simpleMessage("Без ботов"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Тренировка"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Играть с ИИ"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileExperience": m2,
    "profileId": m3,
    "profileLevel": m4,
    "profileNickname": m5,
    "profileRating": m6,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Профиль сохранён"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Выбил"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Пока нет данных"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Попал"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Получил"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("выбыл"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Игрок"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "secondsRemaining": m7,
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "sound": MessageLookupByLibrary.simpleMessage("Звук"),
    "versus": MessageLookupByLibrary.simpleMessage("против"),
    "vibration": MessageLookupByLibrary.simpleMessage("Вибрация"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Крест"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Вперёд, назад и в обе стороны",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Двойной"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Два параллельных снаряда",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Лазер"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Луч насквозь — бьёт всех на линии",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Ракетный залп"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Самонаводящиеся ракеты",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Одиночный"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Один снаряд прямо в цель",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Спираль"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряды расходятся спиралью",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Веер"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Веер из пяти снарядов",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Тройной"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Три снаряда узким веером",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Волна"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Снаряды летят волной",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Победитель:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Вы проиграли!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Вы победили!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Ваш ход"),
  };
}
