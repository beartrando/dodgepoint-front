// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a pt locale. All the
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
  String get localeName => 'pt';

  static String m0(players, size) => "Jogadores: ${players} · vagas: ${size}";

  static String m1(name) => "Vencedor: ${name}";

  static String m2(count) => "Vidas: +${count}";

  static String m3(count) => "+${count} de dano por tiro, permanente";

  static String m4(error) => "Erro: ${error}";

  static String m5(count) => "Jogadores: ${count}";

  static String m6(minutes, seconds) => "${minutes} min ${seconds} s";

  static String m7(count) => "Participantes: ${count}";

  static String m8(experience) => "Experiência: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Nível: ${level}";

  static String m11(nickname) => "Apelido: ${nickname}";

  static String m12(rating) => "Pontuação: ${rating}";

  static String m13(seconds) => "(${seconds} s)";

  static String m14(eliminations) =>
      "Melhor batalha: ${eliminations} eliminações";

  static String m15(button) =>
      "Encha várias fileiras e o botão “${button}” aparecerá";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Excluir conta"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Excluir"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Seu acesso neste dispositivo e seu e-mail serão excluídos. O perfil de jogo (apelido, pontuação, histórico de batalhas) permanece, mas não estará mais vinculado a você. Esta ação não pode ser desfeita.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Excluir a conta?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Conta excluída"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Crescimento"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Você fica maior por um tempo",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Mãos e espadas duas vezes mais fortes por um tempo",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Você não sofre dano por um tempo",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Giro"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Suas mãos e espadas giram mais rápido por um tempo",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Nenhum"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Voltar ao menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Sua base foi destruída",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Batalha cancelada",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Entrar"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "A batalha acabou ou está cheia",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Nenhuma batalha no momento",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Batalhas privadas",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Batalhas"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Batalha pronta, aguarde um instante.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Batalha: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "O servidor não responde. Tente de novo",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Assistir"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Explosão"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Tiros duas vezes maiores durante 10 s",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Arrancada"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Corra mais rápido, até de costas",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage(
      "Velocidade de ataque",
    ),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Sua arma acerta com mais frequência",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Rapidez"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Golpeie 10% mais rápido até cair",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Coração"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Invisibilidade"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Ninguém vê você até você golpear",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Ímã"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Atrai bônus por um tempo",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Multiataque"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 tiro por rajada durante 10 s",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Instinto"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Veja todos por perto, até atrás de você",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Escudo"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Armadura mais larga por um tempo",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Protege de um golpe",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Velocidade"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Corra mais rápido por um tempo",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Armadilha"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Quem pisa fica parado por 2 segundos",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bônus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bônus desconhecido",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Visão ampla"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Veja mais largo por um tempo",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Reforço"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Cancelada"),
    "close": MessageLookupByLibrary.simpleMessage("Fechar"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "A conexão com o servidor foi perdida",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Enviar relatórios de falhas",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Jogador"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Batalha"),
    "draw": MessageLookupByLibrary.simpleMessage("Empate"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Editar perfil"),
    "effects": MessageLookupByLibrary.simpleMessage("Efeitos"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Digite um e-mail válido",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage(
      "E-mail para o Gravatar",
    ),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Sobreviveu até o fim",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Desconectado"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Eliminado"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Inativo"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("Em batalha"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Saiu"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Não entrou"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Voltar ao início"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Pise nele para pegar",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage(
      "Você foi eliminado",
    ),
    "gameOver": MessageLookupByLibrary.simpleMessage("Fim de jogo"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Classificação"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Jogar de novo"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Melhorar"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Pise nela para trocar de arma",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Causados"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Eliminados"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "Ainda não há batalhas",
    ),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Recebidos"),
    "historyTitle": MessageLookupByLibrary.simpleMessage(
      "Histórico de batalhas",
    ),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage(
      "Tela na horizontal",
    ),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível abrir a página",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Carregando..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Não foi possível carregar o idioma. Tente mais tarde.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Partida encerrada"),
    "music": MessageLookupByLibrary.simpleMessage("Música"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptativa"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Silêncio"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Estática"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Assistir à próxima batalha?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Aguardando a próxima batalha…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 caracteres: letras, números, _ e -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "O apelido deve ter 3–16 caracteres: letras, números, _ e -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Apelido"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Sem internet, tentando conectar",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Não é a sua vez"),
    "play": MessageLookupByLibrary.simpleMessage("Jogar"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Jogar de novo"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Treino"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Jogar contra a IA"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 espada"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 papel"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 pedra"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 tesoura"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Política de privacidade",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Perfil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID copiado"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Copiar ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Perfil salvo"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Abates"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Ainda não há dados"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Acertos"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Recebidos"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("fora"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Jogador"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("Reconectando…"),
    "retry": MessageLookupByLibrary.simpleMessage("Tentar de novo"),
    "save": MessageLookupByLibrary.simpleMessage("Salvar"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "O servidor será reiniciado em breve",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Servidor indisponível, tentando conectar",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Configurações"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Duas vezes mais fortes que pedra, papel e tesoura",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Papel"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Vence a pedra, perde para a tesoura",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Pedra"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Vence a tesoura, perde para o papel",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Tesoura"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Vence o papel, perde para a pedra",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Batalhas"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminações"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Acertos dados"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Acertos recebidos"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Sobrevividas"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Estatísticas"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Outra equipe venceu"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("Sua equipe venceu!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Pegue as caixas: elas têm pedra, papel e tesoura",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Arraste no canto inferior esquerdo para se mover",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Pular tutorial"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Mãos roxas são mais fortes: fuja",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Vence quem juntar primeiro as espadas necessárias",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Mãos verdes são mais fracas que as suas: ataque",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Vibração"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Câmera automática: o líder e jogadores aleatórios",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Próximo jogador"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Jogador anterior"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Ver pelos olhos do jogador",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "A batalha não está disponível",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Um raio que atinge todos na linha",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Simples"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Um tiro direto no alvo",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Espiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "O tiro voa em espiral",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Espadas"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "As espadas giram ao seu redor; o direcional direito define onde elas desaceleram",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Onda"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "O tiro voa em onda",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Vencedor:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Você perdeu!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Você venceu!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Sua vez"),
  };
}
