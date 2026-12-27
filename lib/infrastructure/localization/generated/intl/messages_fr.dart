// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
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
  String get localeName => 'fr';

  static String m0(players, size) => "Joueurs : ${players} · places : ${size}";

  static String m1(name) => "Vainqueur : ${name}";

  static String m2(error) => "Erreur : ${error}";

  static String m3(count) => "Joueurs : ${count}";

  static String m4(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m5(count) => "Participants : ${count}";

  static String m6(experience) => "Expérience : ${experience}";

  static String m7(id) => "ID : ${id}";

  static String m8(level) => "Niveau : ${level}";

  static String m9(nickname) => "Pseudo : ${nickname}";

  static String m10(rating) => "Classement : ${rating}";

  static String m11(seconds) => "(${seconds} s)";

  static String m12(eliminations) =>
      "Meilleur combat : ${eliminations} éliminations";

  static String m13(button) =>
      "Remplis plusieurs rangées et le bouton « ${button} » apparaîtra";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage(
      "Supprimer le compte",
    ),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Votre connexion sur cet appareil et votre e-mail seront supprimés. Le profil de jeu (pseudo, classement, historique des combats) est conservé, mais ne sera plus lié à vous. Cette action est irréversible.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Supprimer le compte ?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Compte supprimé"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Croissance"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Tu grandis pendant un moment",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Mains et épées deux fois plus fortes pendant un moment",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Tu ne subis aucun dégât pendant un moment",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Rotation"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Tes mains et tes épées tournent plus vite pendant un moment",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Aucun"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Retour au menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Votre base a été détruite",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("Combat annulé"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Rejoindre"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Le combat est terminé ou complet",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun combat en ce moment",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Combats privés",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Combats"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Combat prêt, un instant.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Combat : Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Le serveur ne répond pas. Réessayez",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Regarder"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Explosion"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Votre arme frappe plus fort",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Vitesse d’attaque"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Votre arme frappe plus souvent",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Cœur"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 vie"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Aimant"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Attire les bonus pendant un moment",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Attaque multiple"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "Plus de coups par attaque",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Bouclier"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Absorbe les coups",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Vitesse"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Courez plus vite pendant un moment",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("Bonus inconnu"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Renfort"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage(
      "Puissance de l’arme +1",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("Annulé"),
    "close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "La connexion au serveur a été perdue",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Envoyer les rapports de plantage",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Joueur"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Combat"),
    "draw": MessageLookupByLibrary.simpleMessage("Égalité"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Modifier le profil"),
    "effects": MessageLookupByLibrary.simpleMessage("Effets"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Saisissez un e-mail valide",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("E-mail pour Gravatar"),
    "error": m2,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "A survécu jusqu’à la fin",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Déconnecté"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Éliminé"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Inactif"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("En combat"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Parti"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("N’a pas rejoint"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage(
      "Retour à l’accueil",
    ),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Marchez dessus pour le ramasser",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Vous êtes éliminé"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Partie terminée"),
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("Classement"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Rejouer"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Améliorer"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Marchez dessus pour changer d’arme",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Infligés"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Éliminés"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun combat pour l’instant",
    ),
    "historyParticipants": m5,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Subis"),
    "historyTitle": MessageLookupByLibrary.simpleMessage(
      "Historique des combats",
    ),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Écran horizontal"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’ouvrir la page",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Impossible de charger la langue. Réessayez plus tard.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Partie terminée"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Regarder le prochain combat ?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "En attente du prochain combat…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 caractères : lettres, chiffres, _ et -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Le pseudo doit comporter 3–16 caractères : lettres, chiffres, _ et -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Pseudo"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Pas d’internet, tentative de connexion",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage(
      "Ce n’est pas votre tour",
    ),
    "play": MessageLookupByLibrary.simpleMessage("Jouer"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Rejouer"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Entraînement"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Jouer contre l’IA"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 épée"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 papier"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 pierre"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 ciseaux"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Politique de confidentialité",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID copié"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Copier l’ID"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil enregistré"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Éliminés"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage(
      "Pas encore de données",
    ),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Touches"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Subies"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("éliminé"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Joueur"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Reconnexion en cours…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "secondsRemaining": m11,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Le serveur va bientôt redémarrer",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Serveur indisponible, tentative de connexion",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Deux fois plus fortes que pierre, papier et ciseaux",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Papier"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Bat la pierre, perd contre les ciseaux",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Pierre"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Bat les ciseaux, perd contre le papier",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Ciseaux"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Battent le papier, perdent contre la pierre",
    ),
    "sound": MessageLookupByLibrary.simpleMessage("Son"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Combats"),
    "statsBest": m12,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Éliminations"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Touches infligées"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Touches subies"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Survécus"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statistiques"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Une autre équipe a gagné",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Votre équipe a gagné !",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutoriel"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Ramasse les coffres : ils contiennent pierre, papier et ciseaux",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Glisse en bas à gauche pour te déplacer",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Passer le tutoriel"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Les mains violettes sont plus fortes : fuis",
    ),
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Le premier à réunir assez d’épées gagne",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Les mains vertes sont plus faibles que les tiennes : frappe-les",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibration"),
    "watchNext": MessageLookupByLibrary.simpleMessage("Joueur suivant"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Joueur précédent"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Le combat n’est pas disponible",
    ),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Croix"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "Devant, derrière et des deux côtés",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("Double"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "Deux tirs parallèles",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Un rayon qui touche tous ceux sur sa ligne",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage(
      "Salve de roquettes",
    ),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Roquettes à tête chercheuse",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Simple"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Un tir droit sur la cible",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spirale"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Les tirs partent en spirale",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Éventail"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Un éventail de cinq tirs",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Épées"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Les épées tournent autour de vous ; le stick droit indique où elles ralentissent",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Triple"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Trois tirs en éventail serré",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Onde"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Les tirs volent en vague",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Vainqueur :"),
    "youLost": MessageLookupByLibrary.simpleMessage("Vous avez perdu !"),
    "youWon": MessageLookupByLibrary.simpleMessage("Vous avez gagné !"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("À vous de jouer"),
  };
}
