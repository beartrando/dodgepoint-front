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

  static String m0(error) => "Fehler: ${error}";

  static String m1(count) => "Spieler: ${count}";

  static String m2(experience) => "Erfahrung: ${experience}";

  static String m3(id) => "ID: ${id}";

  static String m4(level) => "Level: ${level}";

  static String m5(nickname) => "Nickname: ${nickname}";

  static String m6(rating) => "Wertung: ${rating}";

  static String m7(seconds) => "(${seconds} s)";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Keiner"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Zum Menü"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Match abgebrochen",
    ),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Match bereit, einen Moment.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Match: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Server antwortet nicht. Bitte versuche es erneut",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Abgebrochen"),
    "close": MessageLookupByLibrary.simpleMessage("Schließen"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Verbindung zum Server verloren",
    ),
    "draw": MessageLookupByLibrary.simpleMessage("Unentschieden"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Profil bearbeiten"),
    "effects": MessageLookupByLibrary.simpleMessage("Effekte"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Gib eine gültige E-Mail-Adresse ein",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("E-Mail für Gravatar"),
    "error": m0,
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Zur Lobby"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Du bist raus"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Spiel vorbei"),
    "gamePickWeapon": MessageLookupByLibrary.simpleMessage(
      "Rechten Stick antippen / Leertaste – aufheben",
    ),
    "gamePlayers": m1,
    "gameRating": MessageLookupByLibrary.simpleMessage("Rangliste"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Nochmal"),
    "gameWeaponPrimary": MessageLookupByLibrary.simpleMessage("primär"),
    "gameWeaponSecondary": MessageLookupByLibrary.simpleMessage("sekundär"),
    "loading": MessageLookupByLibrary.simpleMessage("Wird geladen..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Sprache konnte nicht geladen werden. Bitte versuche es später erneut.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Match beendet"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 Zeichen: Buchstaben (A–Z), Ziffern, _ und -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nickname: 3–16 Zeichen, Buchstaben (A–Z), Ziffern, _ und -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nickname"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Gegner ist am Zug"),
    "play": MessageLookupByLibrary.simpleMessage("Spielen"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Nochmal spielen"),
    "playNoBots": MessageLookupByLibrary.simpleMessage("Ohne Bots"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Training"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Gegen KI spielen"),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m2,
    "profileId": m3,
    "profileLevel": m4,
    "profileNickname": m5,
    "profileRating": m6,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil gespeichert"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Kills"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Noch keine Daten"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Treffer"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Kassiert"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("raus"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Spieler"),
    "save": MessageLookupByLibrary.simpleMessage("Speichern"),
    "secondsRemaining": m7,
    "settings": MessageLookupByLibrary.simpleMessage("Einstellungen"),
    "sound": MessageLookupByLibrary.simpleMessage("Ton"),
    "versus": MessageLookupByLibrary.simpleMessage("gegen"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Kreuz"),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Doppelt"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponRing": MessageLookupByLibrary.simpleMessage("Ring"),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Raketensalve"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Einzelschuss"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirale"),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Fächer"),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Dreifach"),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Welle"),
    "winner": MessageLookupByLibrary.simpleMessage("Gewinner:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Du hast verloren!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Du hast gewonnen!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Du bist am Zug"),
  };
}
