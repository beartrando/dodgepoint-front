// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(error) => "Error: ${error}";

  static String m1(count) => "Players: ${count}";

  static String m2(experience) => "Experience: ${experience}";

  static String m3(id) => "ID: ${id}";

  static String m4(level) => "Level: ${level}";

  static String m5(nickname) => "Nickname: ${nickname}";

  static String m6(rating) => "Rating: ${rating}";

  static String m7(seconds) => "(${seconds} s)";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("None"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Back to menu"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Battle cancelled"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Battle ready, wait a sec.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Battle: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "The server is not responding. Please try again",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Connection to the server was lost",
    ),
    "draw": MessageLookupByLibrary.simpleMessage("Draw"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edit profile"),
    "effects": MessageLookupByLibrary.simpleMessage("Effects"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("Enter a valid email"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email for Gravatar"),
    "error": m0,
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Back to lobby"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("You are out"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Game over"),
    "gamePlayers": m1,
    "gameRating": MessageLookupByLibrary.simpleMessage("Rating"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Play again"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Step on it to switch weapons",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Failed to load locale. Please try again later.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Match finished"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 characters: letters, digits, _ and -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nickname must be 3–16 characters: letters, digits, _ and -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nickname"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Not your turn"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Play again"),
    "playNoBots": MessageLookupByLibrary.simpleMessage("No bots"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Training"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Play with AI"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileExperience": m2,
    "profileId": m3,
    "profileLevel": m4,
    "profileNickname": m5,
    "profileRating": m6,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profile saved"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Kills"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("No data yet"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Hits"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Taken"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("out"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Player"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "secondsRemaining": m7,
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "sound": MessageLookupByLibrary.simpleMessage("Sound"),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Cross"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Forward, back and to both sides",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Double"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Two parallel shots",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "A beam that hits everyone in line",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Rocket Salvo"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Homing rockets",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Single"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "One shot straight at the target",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Shots spiral outward",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Spread"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "A fan of five shots",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Triple"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Three shots in a narrow fan",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Wave"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Shots fly in a wave",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Winner:"),
    "youLost": MessageLookupByLibrary.simpleMessage("You lost!"),
    "youWon": MessageLookupByLibrary.simpleMessage("You won!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Your turn"),
  };
}
