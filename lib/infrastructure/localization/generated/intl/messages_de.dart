// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a de locale. All the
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
  String get localeName => 'de';

  static String m0(players, size) => "Spieler: ${players} · Plätze: ${size}";

  static String m1(name) => "Sieger: ${name}";

  static String m2(count) => "+${count} Leben";

  static String m3(count) => "+${count} Schaden pro Schuss, dauerhaft";

  static String m4(error) => "Fehler: ${error}";

  static String m5(count) => "Spieler: ${count}";

  static String m6(minutes, seconds) => "${minutes} Min ${seconds} s";

  static String m7(count) => "Teilnehmer: ${count}";

  static String m8(experience) => "Erfahrung: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Level: ${level}";

  static String m11(nickname) => "Nickname: ${nickname}";

  static String m12(rating) => "Wertung: ${rating}";

  static String m13(seconds) => "(${seconds} s)";

  static String m14(eliminations) =>
      "Bester Kampf: ${eliminations} Ausschaltungen";

  static String m15(button) =>
      "Fülle mehrere Reihen, dann erscheint die Taste „${button}“";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Konto löschen"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Abbrechen"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Löschen"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Die Anmeldung auf diesem Gerät und deine E-Mail werden gelöscht. Das Spielprofil (Spitzname, Wertung, Kampfverlauf) bleibt, ist aber nicht mehr mit dir verknüpft. Das kann nicht rückgängig gemacht werden.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Konto löschen?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Konto gelöscht"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Wachstum"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Du wirst eine Zeit lang größer",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Hände und Schwerter sind eine Zeit lang doppelt so stark",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Du nimmst eine Zeit lang keinen Schaden",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Drehung"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Hände und Schwerter drehen sich eine Zeit lang schneller",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Keiner"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Zum Menü"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Deine Basis wurde zerstört",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Match abgebrochen",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Beitreten"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Der Kampf ist vorbei oder voll",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Derzeit keine Kämpfe",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Private Kämpfe",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Kämpfe"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Match bereit, einen Moment.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Match: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Server antwortet nicht. Bitte versuche es erneut",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Zuschauen"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Explosion"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Schüsse sind 10 s lang doppelt so groß",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Spurt"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Schneller laufen, auch rückwärts",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Angriffstempo"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Deine Waffe trifft öfter",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Tempo"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "10 % schneller zuschlagen, bis du fällst",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Herz"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Unsichtbarkeit"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Niemand sieht dich, bis du zuschlägst",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnet"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Zieht eine Zeit lang Boni an",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Mehrfachangriff"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 Schuss pro Salve für 10 s",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Gespür"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Sieh alle in der Nähe, auch hinter dir",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Schild"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Breitere Panzerung für kurze Zeit",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Schützt vor einem Treffer",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Tempo"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Eine Zeit lang schneller laufen",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Falle"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Wer drauftritt, steht 2 Sekunden still",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Unbekannter Bonus",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Weitblick"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Eine Zeit lang weiter sehen",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Verstärkung"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Abgebrochen"),
    "close": MessageLookupByLibrary.simpleMessage("Schließen"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Verbindung zum Server verloren",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Absturzberichte senden",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Spieler"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Kampf"),
    "draw": MessageLookupByLibrary.simpleMessage("Unentschieden"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Profil bearbeiten"),
    "effects": MessageLookupByLibrary.simpleMessage("Effekte"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Gib eine gültige E-Mail-Adresse ein",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("E-Mail für Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Bis zum Ende überlebt",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Getrennt"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Ausgeschieden"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Untätig"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("Im Kampf"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Verlassen"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Nicht beigetreten"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Zur Lobby"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Drauftreten zum Aufheben",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Du bist raus"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Spiel vorbei"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Rangliste"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Nochmal"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Upgrade"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Drauftreten – Waffe wechselt",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Ausgeteilt"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage(
      "Ausgeschaltet",
    ),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Noch keine Kämpfe"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Eingesteckt"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Kampfverlauf"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Querformat"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Seite konnte nicht geöffnet werden",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Wird geladen..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Sprache konnte nicht geladen werden. Bitte versuche es später erneut.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Match beendet"),
    "music": MessageLookupByLibrary.simpleMessage("Musik"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptiv"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Stille"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Statisch"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Den nächsten Kampf ansehen?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Warten auf den nächsten Kampf …",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 Zeichen: Buchstaben (A–Z), Ziffern, _ und -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nickname: 3–16 Zeichen, Buchstaben (A–Z), Ziffern, _ und -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nickname"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Kein Internet, Verbindung wird versucht",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Gegner ist am Zug"),
    "play": MessageLookupByLibrary.simpleMessage("Spielen"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Nochmal spielen"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Training"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Gegen KI spielen"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 Schwert"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 Papier"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 Stein"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 Schere"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Datenschutzerklärung",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID kopiert"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("ID kopieren"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil gespeichert"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Kills"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Noch keine Daten"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Treffer"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Kassiert"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("raus"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Spieler"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Verbindung wird wiederhergestellt…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Erneut versuchen"),
    "save": MessageLookupByLibrary.simpleMessage("Speichern"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Der Server wird bald neu gestartet",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Server nicht erreichbar, Verbindung wird versucht",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Einstellungen"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Doppelt so stark wie Stein, Schere und Papier",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Papier"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Schlägt Stein, verliert gegen Schere",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Stein"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Schlägt Schere, verliert gegen Papier",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Schere"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Schlägt Papier, verliert gegen Stein",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Kämpfe"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Ausschaltungen"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage(
      "Treffer ausgeteilt",
    ),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage(
      "Treffer eingesteckt",
    ),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Überlebt"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statistik"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Ein anderes Team hat gewonnen",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Dein Team hat gewonnen!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Sammle Lootboxen: darin sind Stein, Schere und Papier",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Ziehe unten links, um dich zu bewegen",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage(
      "Tutorial überspringen",
    ),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Violette Hände sind stärker: lauf weg",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Wer zuerst genug Schwerter sammelt, gewinnt",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Grüne Hände sind schwächer als deine: greif sie an",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("gegen"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Automatische Kamera: Führender und zufällige Spieler",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Nächster Spieler"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Vorheriger Spieler"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Mit den Augen des Spielers",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Kampf ist nicht verfügbar",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Strahl, der alle in der Linie trifft",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Einzelschuss"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Ein Schuss direkt aufs Ziel",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirale"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Der Schuss fliegt spiralförmig",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Schwerter"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Schwerter kreisen um dich; der rechte Stick bremst sie in seiner Richtung",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Welle"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Der Schuss fliegt in Wellen",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Gewinner:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Du hast verloren!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Du hast gewonnen!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Du bist am Zug"),
  };
}
