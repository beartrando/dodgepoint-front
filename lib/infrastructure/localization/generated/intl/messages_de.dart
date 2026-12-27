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

  static String m2(error) => "Fehler: ${error}";

  static String m3(count) => "Spieler: ${count}";

  static String m4(minutes, seconds) => "${minutes} Min ${seconds} s";

  static String m5(count) => "Teilnehmer: ${count}";

  static String m6(experience) => "Erfahrung: ${experience}";

  static String m7(id) => "ID: ${id}";

  static String m8(level) => "Level: ${level}";

  static String m9(nickname) => "Nickname: ${nickname}";

  static String m10(rating) => "Wertung: ${rating}";

  static String m11(seconds) => "(${seconds} s)";

  static String m12(eliminations) =>
      "Bester Kampf: ${eliminations} Ausschaltungen";

  static String m13(button) =>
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
      "Deine Waffe trifft härter",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Angriffstempo"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Deine Waffe trifft öfter",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Herz"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 Leben"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnet"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Zieht eine Zeit lang Boni an",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Mehrfachangriff"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "Mehr Treffer pro Angriff",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Schild"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("Fängt Treffer ab"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Tempo"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Eine Zeit lang schneller laufen",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Unbekannter Bonus",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Verstärkung"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage(
      "Waffenstärke +1",
    ),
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
    "error": m2,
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
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("Rangliste"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Nochmal"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Upgrade"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Drauftreten – Waffe wechselt",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Ausgeteilt"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage(
      "Ausgeschaltet",
    ),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Noch keine Kämpfe"),
    "historyParticipants": m5,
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
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID kopiert"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("ID kopieren"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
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
    "secondsRemaining": m11,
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
    "sound": MessageLookupByLibrary.simpleMessage("Ton"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Kämpfe"),
    "statsBest": m12,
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
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Wer zuerst genug Schwerter sammelt, gewinnt",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Grüne Hände sind schwächer als deine: greif sie an",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("gegen"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "watchNext": MessageLookupByLibrary.simpleMessage("Nächster Spieler"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Vorheriger Spieler"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Kampf ist nicht verfügbar",
    ),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Kreuz"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Nach vorn, hinten und zu beiden Seiten",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Doppelt"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Zwei parallele Schüsse",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Strahl, der alle in der Linie trifft",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Raketensalve"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Zielsuchende Raketen",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Einzelschuss"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Ein Schuss direkt aufs Ziel",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirale"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Schüsse fliegen spiralförmig",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Fächer"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Fächer aus fünf Schüssen",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Schwerter"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Schwerter kreisen um dich; der rechte Stick bremst sie in seiner Richtung",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Dreifach"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Drei Schüsse im engen Fächer",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Welle"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Schüsse fliegen in Wellen",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Gewinner:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Du hast verloren!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Du hast gewonnen!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Du bist am Zug"),
  };
}
