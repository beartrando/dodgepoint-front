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

  static String m0(players, size) => "Players: ${players} · seats: ${size}";

  static String m1(name) => "Winner: ${name}";

  static String m2(count) => "Lives: +${count}";

  static String m3(count) => "+${count} damage per shot, permanent";

  static String m4(error) => "Error: ${error}";

  static String m5(count) => "Players: ${count}";

  static String m6(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m7(count) => "Participants: ${count}";

  static String m8(experience) => "Experience: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Level: ${level}";

  static String m11(nickname) => "Nickname: ${nickname}";

  static String m12(rating) => "Rating: ${rating}";

  static String m13(seconds) => "(${seconds} s)";

  static String m14(eliminations) =>
      "Best battle: ${eliminations} eliminations";

  static String m15(button) =>
      "Fill several rows and the “${button}” button appears";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Delete account"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Delete"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Your sign-in on this device and your email will be deleted. The game profile (nickname, rating, battle history) stays but will no longer be linked to you. This cannot be undone.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete account?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Account deleted"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Growth"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "You grow bigger for a while",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Hands and swords are twice as strong for a while",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "You take no damage for a while",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Spin"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Your hands and swords spin faster for a while",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("None"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Back to menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Your base was destroyed",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Battle cancelled"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Join"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "The battle is over or full",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "No battles right now",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Private battles",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Battles"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Battle ready, wait a sec.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Battle: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "The server is not responding. Please try again",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Watch"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Blast"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Shots are twice as big for 10 s",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Dash"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Run faster, even backwards",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Attack speed"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Your weapon hits more often",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Haste"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Strike 10% faster until you fall",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Heart"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Invisibility"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Nobody sees you until you strike",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnet"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Pulls bonuses to you for a while",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Multi-attack"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 shot per volley for 10 s",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Sense"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "See everyone nearby, even behind you",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Shield"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Wider armor for a while",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Saves you from one strike",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Speed"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Run faster for a while",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Trap"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Whoever steps on it stands still for 2 seconds",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("Unknown bonus"),
    "bonusView": MessageLookupByLibrary.simpleMessage("Wide view"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "See wider for a while",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Boost"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Connection to the server was lost",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage("Send crash reports"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Player"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Battle"),
    "draw": MessageLookupByLibrary.simpleMessage("Draw"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edit profile"),
    "effects": MessageLookupByLibrary.simpleMessage("Effects"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("Enter a valid email"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email for Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Survived to the end",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Eliminated"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Idle"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("In battle"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Left"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Did not join"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Back to lobby"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Step on it to pick up",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("You are out"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Game over"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Rating"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Play again"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Upgrade"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Step on it to switch weapons",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Dealt"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Eliminated"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("No battles yet"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Taken"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Battle history"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Landscape screen"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Could not open the page",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Failed to load locale. Please try again later.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Match finished"),
    "music": MessageLookupByLibrary.simpleMessage("Music"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptive"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Silence"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Static"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Watch the next battle?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for the next battle…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 characters: letters, digits, _ and -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nickname must be 3–16 characters: letters, digits, _ and -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nickname"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "No internet, trying to connect",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Not your turn"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Play again"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Training"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Play with AI"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 sword"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 paper"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 rock"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 scissors"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("Privacy policy"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID copied"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Copy ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profile saved"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Kills"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("No data yet"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Hits"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Taken"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("out"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Player"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("Reconnecting…"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "The server will restart soon",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Server unavailable, trying to connect",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Twice as strong as rock, paper and scissors",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Paper"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Beats rock, loses to scissors",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Rock"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Beats scissors, loses to paper",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Scissors"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Beats paper, loses to rock",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Battles"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminations"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Hits dealt"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Hits taken"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Survived"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statistics"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Another team won"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("Your team won!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Collect loot boxes: they hold rocks, scissors and paper",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Drag at the bottom left to move",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Skip tutorial"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Purple hands are stronger: run away",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "The first to collect enough swords wins",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Green hands are weaker than yours: hit them",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Auto camera: the leader and random players",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Next player"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Previous player"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "See through the player\'s eyes",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "The battle is unavailable",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "A beam that hits everyone in line",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Single"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "One shot straight at the target",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "The shot flies in a spiral",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Swords"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Swords spin around you; the right stick sets where they slow down",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Wave"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "The shot flies in a wave",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Winner:"),
    "youLost": MessageLookupByLibrary.simpleMessage("You lost!"),
    "youWon": MessageLookupByLibrary.simpleMessage("You won!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Your turn"),
  };
}
