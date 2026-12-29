// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a pl locale. All the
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
  String get localeName => 'pl';

  static String m0(players, size) => "Gracze: ${players} · miejsca: ${size}";

  static String m1(name) => "Zwycięzca: ${name}";

  static String m2(count) => "Życia: +${count}";

  static String m3(count) => "+${count} do obrażeń strzału, na stałe";

  static String m4(error) => "Błąd: ${error}";

  static String m5(count) => "Gracze: ${count}";

  static String m6(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m7(count) => "Uczestnicy: ${count}";

  static String m8(experience) => "Doświadczenie: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Poziom: ${level}";

  static String m11(nickname) => "Nick: ${nickname}";

  static String m12(rating) => "Ranking: ${rating}";

  static String m13(seconds) => "(${seconds} s)";

  static String m14(eliminations) =>
      "Najlepsza walka, eliminacje: ${eliminations}";

  static String m15(button) =>
      "Zapełnij kilka rzędów, a pojawi się przycisk „${button}”";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Usuń konto"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Anuluj"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Usuń"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Logowanie na tym urządzeniu i twój e-mail zostaną usunięte. Profil gry (nick, ranking, historia walk) pozostanie, ale nie będzie już z tobą powiązany. Tej operacji nie można cofnąć.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("Usunąć konto?"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Konto usunięte"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Wzrost"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Przez chwilę jesteś większy",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Dłonie i miecze przez chwilę są dwa razy silniejsze",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Przez chwilę nie otrzymujesz obrażeń",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Obrót"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Dłonie i miecze przez chwilę kręcą się szybciej",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Awatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Brak"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Wróć do menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Twoja baza została zniszczona",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Walka anulowana"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Dołącz"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Walka się skończyła lub jest pełna",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Obecnie brak walk",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Prywatne walki",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Walki"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Walka gotowa, chwileczkę.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Walka: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Serwer nie odpowiada. Spróbuj ponownie",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Oglądaj"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Wybuch"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Strzały dwa razy większe przez 10 s",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Zryw"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Biegasz szybciej, nawet tyłem",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Szybkość ataku"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Broń uderza częściej",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Szybkość"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Uderzasz o 10% szybciej, aż padniesz",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Serce"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Niewidzialność"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Nikt cię nie widzi, dopóki nie uderzysz",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnes"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Przez chwilę przyciąga bonusy",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Multiatak"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 strzał w salwie przez 10 s",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Wyczucie"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Widzisz wszystkich w pobliżu, nawet za plecami",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Tarcza"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Szerszy pancerz na chwilę",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Chroni przed jednym ciosem",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Szybkość"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Przez chwilę biegasz szybciej",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Pułapka"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Kto na nią wejdzie, stoi 2 sekundy",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("Nieznany bonus"),
    "bonusView": MessageLookupByLibrary.simpleMessage("Szeroki widok"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Przez chwilę widzisz szerzej",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Wzmocnienie"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Anulowano"),
    "close": MessageLookupByLibrary.simpleMessage("Zamknij"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Utracono połączenie z serwerem",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Wysyłaj raporty o awariach",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Gracz"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Walka"),
    "draw": MessageLookupByLibrary.simpleMessage("Remis"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edytuj profil"),
    "effects": MessageLookupByLibrary.simpleMessage("Efekty"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Podaj poprawny e-mail",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("E-mail dla Gravatara"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Przetrwanie do końca",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Rozłączenie"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Eliminacja"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Bezczynność"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("W walce"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Wyjście"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Bez dołączenia"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Wróć do lobby"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Wejdź na niego, by go zebrać",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Odpadasz z gry"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Koniec gry"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Ranking"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Zagraj ponownie"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Ulepsz"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Wejdź na nią, by zmienić broń",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Zadane"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage(
      "Wyeliminowani",
    ),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Brak walk"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Otrzymane"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Historia walk"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Ekran poziomy"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Nie udało się otworzyć strony",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Ładowanie..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Nie udało się wczytać języka. Spróbuj później.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Mecz zakończony"),
    "music": MessageLookupByLibrary.simpleMessage("Muzyka"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptacyjna"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Cisza"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Statyczna"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Obejrzeć następną walkę?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Oczekiwanie na następną walkę…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 znaków: litery, cyfry, _ i -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nick musi mieć 3–16 znaków: litery, cyfry, _ i -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nick"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Brak internetu, próbujemy się połączyć",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Nie twoja kolej"),
    "play": MessageLookupByLibrary.simpleMessage("Graj"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Zagraj ponownie"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Trening"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Graj z SI"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 miecz"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 papier"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 kamień"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 nożyce"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Polityka prywatności",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("Skopiowano ID"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Kopiuj ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil zapisany"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Eliminacje"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Brak danych"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Trafienia"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Otrzymane"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("poza grą"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Gracz"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Przywracanie połączenia…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Ponów"),
    "save": MessageLookupByLibrary.simpleMessage("Zapisz"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Serwer zostanie wkrótce uruchomiony ponownie",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Serwer niedostępny, próbujemy się połączyć",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Ustawienia"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Dwa razy silniejsze niż kamień, papier i nożyce",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Papier"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Wygrywa z kamieniem, przegrywa z nożycami",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Kamień"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Wygrywa z nożycami, przegrywa z papierem",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Nożyce"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Wygrywają z papierem, przegrywają z kamieniem",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Walki"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminacje"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Zadane trafienia"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage(
      "Otrzymane trafienia",
    ),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Przetrwane"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statystyki"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Wygrała inna drużyna"),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Twoja drużyna wygrała!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Samouczek"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Zbieraj skrzynki: są w nich kamień, papier i nożyce",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Przeciągaj w lewym dolnym rogu, aby się poruszać",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Pomiń samouczek"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Fioletowe ręce są silniejsze: uciekaj",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Wygrywa ten, kto pierwszy zbierze wymaganą liczbę mieczy",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Zielone ręce są słabsze od twoich: atakuj je",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Wibracje"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Automatyczna kamera: lider i losowi gracze",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Następny gracz"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Poprzedni gracz"),
    "watchShadows": MessageLookupByLibrary.simpleMessage("Patrz oczami gracza"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Walka jest niedostępna",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Promień trafiający wszystkich na linii",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Pojedynczy"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Jeden strzał prosto w cel",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirala"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Strzał leci spiralą",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Miecze"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Miecze krążą wokół ciebie; prawa gałka wyznacza, gdzie zwalniają",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Fala"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage("Strzał leci falą"),
    "winner": MessageLookupByLibrary.simpleMessage("Zwycięzca:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Przegrana!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Wygrana!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Twoja kolej"),
  };
}
