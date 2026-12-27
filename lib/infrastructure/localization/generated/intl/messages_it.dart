// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a it locale. All the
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
  String get localeName => 'it';

  static String m0(players, size) => "Giocatori: ${players} · posti: ${size}";

  static String m1(name) => "Vincitore: ${name}";

  static String m2(error) => "Errore: ${error}";

  static String m3(count) => "Giocatori: ${count}";

  static String m4(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m5(count) => "Partecipanti: ${count}";

  static String m6(experience) => "Esperienza: ${experience}";

  static String m7(id) => "ID: ${id}";

  static String m8(level) => "Livello: ${level}";

  static String m9(nickname) => "Nickname: ${nickname}";

  static String m10(rating) => "Punteggio: ${rating}";

  static String m11(seconds) => "(${seconds} s)";

  static String m12(eliminations) =>
      "Migliore battaglia: ${eliminations} eliminazioni";

  static String m13(button) =>
      "Riempi più file e apparirà il pulsante «${button}»";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Elimina account"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Annulla"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Elimina"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "L’accesso su questo dispositivo e la tua e-mail verranno eliminati. Il profilo di gioco (nickname, punteggio, cronologia battaglie) resta, ma non sarà più collegato a te. L’operazione non può essere annullata.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Eliminare l’account?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Account eliminato"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Crescita"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Diventi più grande per un po’",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Mani e spade due volte più forti per un po’",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Non subisci danni per un po’",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Rotazione"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Mani e spade girano più veloci per un po’",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Nessuno"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Torna al menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "La tua base è stata distrutta",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Battaglia annullata",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Entra"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "La battaglia è finita o al completo",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Nessuna battaglia al momento",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Battaglie private",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Battaglie"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Battaglia pronta, attendi un attimo.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage(
      "Battaglia: Dodgepoint",
    ),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Il server non risponde. Riprova",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Guarda"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Esplosione"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "La tua arma colpisce più forte",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Velocità d’attacco"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "La tua arma colpisce più spesso",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Cuore"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 vita"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnete"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Attira i bonus per un po’",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Attacco multiplo"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "Più colpi per attacco",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Scudo"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("Assorbe i colpi"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Velocità"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Corri più veloce per un po’",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bonus sconosciuto",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Potenziamento"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage(
      "Potenza dell’arma +1",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Annullata"),
    "close": MessageLookupByLibrary.simpleMessage("Chiudi"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Connessione al server persa",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Invia segnalazioni di arresto anomalo",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Giocatore"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Battaglia"),
    "draw": MessageLookupByLibrary.simpleMessage("Pareggio"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Modifica profilo"),
    "effects": MessageLookupByLibrary.simpleMessage("Effetti"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Inserisci un’e-mail valida",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("E-mail per Gravatar"),
    "error": m2,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Sopravvissuto fino alla fine",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Disconnesso"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Eliminato"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Inattivo"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("In battaglia"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Uscito"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Non è entrato"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Torna alla home"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Passaci sopra per raccoglierlo",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Sei eliminato"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Fine partita"),
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("Classifica"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Gioca ancora"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Potenzia"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Passaci sopra per cambiare arma",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Inflitti"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Eliminati"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "Ancora nessuna battaglia",
    ),
    "historyParticipants": m5,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Subiti"),
    "historyTitle": MessageLookupByLibrary.simpleMessage(
      "Cronologia battaglie",
    ),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage(
      "Schermo orizzontale",
    ),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Impossibile aprire la pagina",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Caricamento..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Impossibile caricare la lingua. Riprova più tardi.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Partita finita"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Guardare la prossima battaglia?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "In attesa della prossima battaglia…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 caratteri: lettere, cifre, _ e -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Il nickname deve avere 3–16 caratteri: lettere, cifre, _ e -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nickname"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Nessuna connessione a internet, nuovo tentativo",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Non tocca a te"),
    "play": MessageLookupByLibrary.simpleMessage("Gioca"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Gioca ancora"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Allenamento"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Gioca contro l’IA"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 spada"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 carta"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 sasso"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 forbici"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Informativa sulla privacy",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profilo"),
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID copiato"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Copia ID"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profilo salvato"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Uccisioni"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Ancora nessun dato"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Colpi"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Subiti"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("fuori"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Giocatore"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Riconnessione in corso…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Riprova"),
    "save": MessageLookupByLibrary.simpleMessage("Salva"),
    "secondsRemaining": m11,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Il server verrà riavviato a breve",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Server non disponibile, tentativo di connessione",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Impostazioni"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Forti il doppio di sasso, carta e forbici",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Carta"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Batte il sasso, perde contro le forbici",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Sasso"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Batte le forbici, perde contro la carta",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Forbici"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Battono la carta, perdono contro il sasso",
    ),
    "sound": MessageLookupByLibrary.simpleMessage("Suono"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Battaglie"),
    "statsBest": m12,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminazioni"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Colpi inflitti"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Colpi subiti"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Sopravvissute"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statistiche"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Ha vinto un\'altra squadra",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "La tua squadra ha vinto!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Raccogli le casse: contengono sasso, carta e forbici",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Trascina in basso a sinistra per muoverti",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Salta il tutorial"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Le mani viola sono più forti: scappa",
    ),
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Vince chi raccoglie per primo abbastanza spade",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Le mani verdi sono più deboli delle tue: colpiscile",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibrazione"),
    "watchNext": MessageLookupByLibrary.simpleMessage("Giocatore successivo"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage(
      "Giocatore precedente",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "La battaglia non è disponibile",
    ),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Croce"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Avanti, indietro e su entrambi i lati",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Doppio"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Due colpi paralleli",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Un raggio che colpisce tutti sulla linea",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Salva di razzi"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Razzi a ricerca",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Singolo"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Un colpo dritto al bersaglio",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirale"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "I colpi si aprono a spirale",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Ventaglio"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Un ventaglio di cinque colpi",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Spade"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Le spade ruotano intorno a te; la levetta destra indica dove rallentano",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Triplo"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Tre colpi a ventaglio stretto",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Onda"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "I colpi volano a onda",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Vincitore:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Hai perso!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Hai vinto!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Tocca a te"),
  };
}
