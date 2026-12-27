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

  static String m0(players, size) => "Участников: ${players} · мест: ${size}";

  static String m1(name) => "Победитель: ${name}";

  static String m2(error) => "Ошибка: ${error}";

  static String m3(count) => "Игроков: ${count}";

  static String m4(minutes, seconds) => "${minutes} мин ${seconds} с";

  static String m5(count) => "Участников: ${count}";

  static String m6(experience) => "Опыт: ${experience}";

  static String m7(id) => "ID: ${id}";

  static String m8(level) => "Уровень: ${level}";

  static String m9(nickname) => "Никнейм: ${nickname}";

  static String m10(rating) => "Рейтинг: ${rating}";

  static String m11(seconds) => "(${seconds} с)";

  static String m12(eliminations) => "Лучший бой: ${eliminations} выбиваний";

  static String m13(button) =>
      "Набери несколько полных рядов — появится кнопка «${button}»";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Удалить аккаунт"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Удалить"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Будут удалены вход в игру с этого устройства и email. Игровой профиль (ник, рейтинг, история боёв) останется, но больше не будет связан с вами. Отменить нельзя.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить аккаунт?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Аккаунт удалён"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Рост"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Ты становишься больше на время",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Руки и мечи вдвое сильнее на время",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Не получаешь урона на время",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Вращение"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Руки и мечи крутятся быстрее на время",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Аватарка"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Нет"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Выйти в меню"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Ваша база разрушена",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Матч отменён"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Присоединиться"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Бой закончился или в нём нет мест",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage("Сейчас боёв нет"),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Приватные бои",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Бои"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Матч готов, подождите секунду.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Матч: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер не отвечает. Попробуйте ещё раз",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Смотреть"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Взрыв"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Оружие бьёт сильнее",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Скорость атаки"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Оружие бьёт чаще",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Сердце"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 жизнь"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Магнит"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Притягивает бонусы к тебе на время",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Мультиатака"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "Больше ударов за одну атаку",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Щит"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Поглощает попадания",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Скорость"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Быстрее бегаешь на время",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Бонус"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Неизвестный бонус",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Усиление"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage(
      "Сила оружия +1",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Отменено"),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Соединение с сервером потеряно",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Отправлять отчёты о сбоях",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Игрок"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Бой"),
    "draw": MessageLookupByLibrary.simpleMessage("Ничья"),
    "editProfile": MessageLookupByLibrary.simpleMessage(
      "Редактировать профиль",
    ),
    "effects": MessageLookupByLibrary.simpleMessage("Эффекты"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный email",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email для Gravatar"),
    "error": m2,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Дожил до конца",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Отключился"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Выбыл"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Бездействовал"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("В бою"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Вышел"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Не подключился"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("В лобби"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — подберёшь",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Вы выбыли"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Игра окончена"),
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("Рейтинг"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Заново"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Апгрейд"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Наступи — оружие сменится",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Нанёс"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Выбил"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Боёв пока нет"),
    "historyParticipants": m5,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Получил"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("История боёв"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage(
      "Горизонтальный экран",
    ),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось открыть страницу",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Загрузка..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить язык. Попробуйте ещё раз позже.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Матч завершён"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Подключиться к следующему бою?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Ждём следующий бой…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 символов: латиница, цифры, _ и -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Никнейм: 3–16 символов, латиница, цифры, _ и -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Никнейм"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Нет интернета, пробуем подключиться",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Ход соперника"),
    "play": MessageLookupByLibrary.simpleMessage("Играть"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Играть ещё"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Тренировка"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Играть с ИИ"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 меч"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 бумага"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 камень"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 ножницы"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Политика конфиденциальности",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID скопирован"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Скопировать ID"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Профиль сохранён"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Выбил"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Пока нет данных"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Попал"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Получил"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("выбыл"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Игрок"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Восстанавливаем связь…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "secondsRemaining": m11,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Сервер будет скоро перезагружен",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сервер недоступен, пробуем подключиться",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Вдвое сильнее камня, ножниц и бумаги",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Бумага"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Сильнее камня, слабее ножниц",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Камень"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Сильнее ножниц, слабее бумаги",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Ножницы"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Сильнее бумаги, слабее камня",
    ),
    "sound": MessageLookupByLibrary.simpleMessage("Звук"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Боёв"),
    "statsBest": m12,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Выбиваний"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Попаданий нанёс"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Попаданий получил"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Дожил до конца"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Статистика"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Победила другая команда",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Ваша команда победила!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Обучение"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Собирай лутбоксы: в них камни, ножницы и бумага",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Веди пальцем слева внизу, чтобы двигаться",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Пропустить обучение"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Фиолетовые руки сильнее — убегай",
    ),
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Побеждает тот, кто первым соберёт нужное число мечей",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Зелёные руки слабее твоих — бей их",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("против"),
    "vibration": MessageLookupByLibrary.simpleMessage("Вибрация"),
    "watchNext": MessageLookupByLibrary.simpleMessage("Следующий игрок"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Предыдущий игрок"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("Бой недоступен"),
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
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Мечи"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Мечи вращаются вокруг тебя; правый стик — где они медленнее",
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
