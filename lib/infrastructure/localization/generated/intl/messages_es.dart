// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a es locale. All the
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
  String get localeName => 'es';

  static String m0(players, size) => "Jugadores: ${players} · plazas: ${size}";

  static String m1(name) => "Ganador: ${name}";

  static String m2(count) => "Vidas: +${count}";

  static String m3(count) => "+${count} de daño por disparo, permanente";

  static String m4(error) => "Error: ${error}";

  static String m5(count) => "Jugadores: ${count}";

  static String m6(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m7(count) => "Participantes: ${count}";

  static String m8(experience) => "Experiencia: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Nivel: ${level}";

  static String m11(nickname) => "Apodo: ${nickname}";

  static String m12(rating) => "Puntuación: ${rating}";

  static String m13(seconds) => "(${seconds} s)";

  static String m14(eliminations) =>
      "Mejor batalla: ${eliminations} eliminaciones";

  static String m15(button) =>
      "Llena varias filas y aparecerá el botón «${button}»";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Eliminar cuenta"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Eliminar"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Se eliminarán tu acceso en este dispositivo y tu correo. El perfil de juego (apodo, puntuación, historial de batallas) se conserva, pero ya no estará vinculado a ti. Esta acción no se puede deshacer.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "¿Eliminar la cuenta?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Cuenta eliminada"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Crecimiento"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Te haces más grande durante un tiempo",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Manos y espadas el doble de fuertes durante un tiempo",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "No recibes daño durante un tiempo",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Giro"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Tus manos y espadas giran más rápido durante un tiempo",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Ninguno"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Volver al menú"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Tu base ha sido destruida",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Batalla cancelada",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Unirse"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "La batalla ha terminado o está llena",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "No hay batallas ahora",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Batallas privadas",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Batallas"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Batalla lista, espera un segundo.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Batalla: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "El servidor no responde. Inténtalo de nuevo",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Ver"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Explosión"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Disparos el doble de grandes durante 10 s",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Carrera"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Corres más rápido, incluso hacia atrás",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage(
      "Velocidad de ataque",
    ),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Tu arma golpea más a menudo",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Rapidez"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Golpeas un 10 % más rápido hasta caer",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Corazón"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Invisibilidad"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Nadie te ve hasta que golpeas",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Imán"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Atrae bonificaciones durante un tiempo",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Multiataque"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 disparo por ráfaga durante 10 s",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Instinto"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Ves a todos los cercanos, incluso detrás",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Escudo"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Armadura más ancha por un tiempo",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Te salva de un golpe",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Velocidad"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Corres más rápido durante un tiempo",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Trampa"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Quien la pisa se queda quieto 2 segundos",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonificación"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bonificación desconocida",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Visión amplia"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Ves más ancho por un tiempo",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Refuerzo"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelada"),
    "close": MessageLookupByLibrary.simpleMessage("Cerrar"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Se perdió la conexión con el servidor",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Enviar informes de fallos",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Jugador"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Batalla"),
    "draw": MessageLookupByLibrary.simpleMessage("Empate"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Editar perfil"),
    "effects": MessageLookupByLibrary.simpleMessage("Efectos"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Introduce un correo válido",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Correo para Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Sobrevivió hasta el final",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Desconectado"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Eliminado"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Inactivo"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("En batalla"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Salió"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("No se unió"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Volver al inicio"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Písala para recogerla",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Estás eliminado"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Fin de la partida"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Clasificación"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Jugar de nuevo"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Mejorar"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Písala para cambiar de arma",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Infligidos"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Eliminados"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Aún no hay batallas"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Recibidos"),
    "historyTitle": MessageLookupByLibrary.simpleMessage(
      "Historial de batallas",
    ),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage(
      "Pantalla horizontal",
    ),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo abrir la página",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Cargando..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "No se pudo cargar el idioma. Inténtalo más tarde.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Partida terminada"),
    "music": MessageLookupByLibrary.simpleMessage("Música"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptativa"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Silencio"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Estática"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "¿Ver la siguiente batalla?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Esperando la siguiente batalla…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 caracteres: letras, números, _ y -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "El apodo debe tener 3–16 caracteres: letras, números, _ y -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Apodo"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Sin internet, intentando conectar",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("No es tu turno"),
    "play": MessageLookupByLibrary.simpleMessage("Jugar"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Jugar de nuevo"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Entrenamiento"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Jugar contra la IA"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 espada"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 papel"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 piedra"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 tijeras"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Política de privacidad",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Perfil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID copiado"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Copiar ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Perfil guardado"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Bajas"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Aún no hay datos"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Golpes"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Recibidos"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("fuera"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Jugador"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Restableciendo la conexión…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Reintentar"),
    "save": MessageLookupByLibrary.simpleMessage("Guardar"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "El servidor se reiniciará pronto",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Servidor no disponible, intentando conectar",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Ajustes"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "El doble de fuertes que piedra, papel y tijeras",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Papel"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Vence a la piedra, pierde contra las tijeras",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Piedra"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Vence a las tijeras, pierde contra el papel",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Tijeras"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Vencen al papel, pierden contra la piedra",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Batallas"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminaciones"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Golpes dados"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Golpes recibidos"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Sobrevividas"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Estadísticas"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Ha ganado otro equipo"),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "¡Tu equipo ha ganado!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Recoge cajas de botín: contienen piedra, papel y tijera",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Desliza abajo a la izquierda para moverte",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Omitir tutorial"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Las manos moradas son más fuertes: huye",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Gana quien reúna primero las espadas necesarias",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Las manos verdes son más débiles que las tuyas: golpéalas",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibración"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Cámara automática: el líder y jugadores al azar",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Jugador siguiente"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Jugador anterior"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Ver con los ojos del jugador",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "La batalla no está disponible",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Láser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Un rayo que alcanza a todos en línea",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Simple"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Un disparo directo al objetivo",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Espiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "El disparo vuela en espiral",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Espadas"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Las espadas giran a tu alrededor; el stick derecho marca dónde se frenan",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Onda"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "El disparo vuela en onda",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Ganador:"),
    "youLost": MessageLookupByLibrary.simpleMessage("¡Has perdido!"),
    "youWon": MessageLookupByLibrary.simpleMessage("¡Has ganado!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Tu turno"),
  };
}
