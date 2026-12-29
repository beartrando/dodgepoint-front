// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ko locale. All the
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
  String get localeName => 'ko';

  static String m0(players, size) => "플레이어: ${players} · 자리: ${size}";

  static String m1(name) => "승자: ${name}";

  static String m2(count) => "생명 +${count}";

  static String m3(count) => "탄 피해 +${count}, 영구";

  static String m4(error) => "오류: ${error}";

  static String m5(count) => "플레이어: ${count}";

  static String m6(minutes, seconds) => "${minutes}분 ${seconds}초";

  static String m7(count) => "참가자: ${count}";

  static String m8(experience) => "경험치: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "레벨: ${level}";

  static String m11(nickname) => "닉네임: ${nickname}";

  static String m12(rating) => "평점: ${rating}";

  static String m13(seconds) => "(${seconds}초)";

  static String m14(eliminations) => "최고의 전투: ${eliminations}명 처치";

  static String m15(button) => "여러 줄을 채우면 “${button}” 버튼이 나타나요";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("계정 삭제"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("취소"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("삭제"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "이 기기의 로그인 정보와 이메일이 삭제됩니다. 게임 프로필(닉네임, 평점, 전투 기록)은 남지만 더 이상 회원님과 연결되지 않습니다. 이 작업은 되돌릴 수 없습니다.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("계정을 삭제할까요?"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("계정이 삭제되었습니다"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("성장"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage("잠시 동안 몸집이 커집니다"),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "잠시 동안 손과 검이 두 배 강해집니다",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "잠시 동안 피해를 받지 않습니다",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("회전"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "잠시 동안 손과 검이 더 빨리 돕니다",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("아바타"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("없음"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("메뉴로 돌아가기"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("기지가 파괴되었습니다"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("전투가 취소되었습니다"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("참가"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "전투가 끝났거나 가득 찼습니다",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage("현재 전투가 없습니다"),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage("비공개 전투"),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("전투"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "전투 준비 완료, 잠시만 기다리세요.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("전투: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "서버가 응답하지 않습니다. 다시 시도하세요",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("관전"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("폭발"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage("10초 동안 탄 크기 2배"),
    "bonusDash": MessageLookupByLibrary.simpleMessage("질주"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage("뒤로 갈 때도 더 빨리 달립니다"),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("공격 속도"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage("무기가 더 자주 공격합니다"),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("민첩"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "쓰러질 때까지 공격이 10% 빨라집니다",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("하트"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("투명화"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "공격하기 전까지 아무도 보지 못합니다",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("자석"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "잠시 동안 보너스를 끌어당깁니다",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("다중 공격"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "10초 동안 한 번에 +1발",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("감지"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage("등 뒤까지 근처의 모두를 봅니다"),
    "bonusShield": MessageLookupByLibrary.simpleMessage("방패"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("잠시 동안 더 넓은 방어구"),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "공격을 한 번 막아 줍니다",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("속도"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage("잠시 동안 더 빨리 달립니다"),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("덫"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage("밟으면 2초간 멈춥니다"),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("보너스"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("알 수 없는 보너스"),
    "bonusView": MessageLookupByLibrary.simpleMessage("넓은 시야"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage("잠시 동안 더 넓게 봅니다"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("강화"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("취소됨"),
    "close": MessageLookupByLibrary.simpleMessage("닫기"),
    "connectionLost": MessageLookupByLibrary.simpleMessage("서버와의 연결이 끊어졌습니다"),
    "crashReports": MessageLookupByLibrary.simpleMessage("오류 보고서 보내기"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("플레이어"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("전투"),
    "draw": MessageLookupByLibrary.simpleMessage("무승부"),
    "editProfile": MessageLookupByLibrary.simpleMessage("프로필 편집"),
    "effects": MessageLookupByLibrary.simpleMessage("효과음"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("올바른 이메일을 입력하세요"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Gravatar 이메일"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage("끝까지 생존"),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("연결 끊김"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("탈락"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("자리 비움"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("전투 중"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("나감"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("참가하지 않음"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("로비로 돌아가기"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage("밟으면 획득합니다"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("탈락했습니다"),
    "gameOver": MessageLookupByLibrary.simpleMessage("게임 종료"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("순위"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("다시 플레이"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("업그레이드"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage("밟으면 무기가 바뀝니다"),
    "historyDealt": MessageLookupByLibrary.simpleMessage("가한 공격"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("처치"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("아직 전투가 없습니다"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("받은 공격"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("전투 기록"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("가로 화면"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("페이지를 열 수 없습니다"),
    "loading": MessageLookupByLibrary.simpleMessage("불러오는 중..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "언어를 불러오지 못했습니다. 나중에 다시 시도하세요.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("경기 종료"),
    "music": MessageLookupByLibrary.simpleMessage("음악"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("적응형"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("무음"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("고정"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage("다음 전투를 관전할까요?"),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage("다음 전투를 기다리는 중…"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3~16자: 문자, 숫자, _ 및 -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "닉네임은 3~16자의 문자, 숫자, _ 및 -만 사용할 수 있습니다",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("닉네임"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "인터넷에 연결되어 있지 않습니다. 연결을 시도하는 중입니다",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("내 차례가 아님"),
    "play": MessageLookupByLibrary.simpleMessage("플레이"),
    "playAgain": MessageLookupByLibrary.simpleMessage("다시 플레이"),
    "playTraining": MessageLookupByLibrary.simpleMessage("훈련"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("AI와 대결"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 검"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 보"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 바위"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 가위"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("개인정보처리방침"),
    "profile": MessageLookupByLibrary.simpleMessage("프로필"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID가 복사되었습니다"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("ID 복사"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("프로필이 저장되었습니다"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("처치"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("아직 데이터가 없습니다"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("적중"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("피격"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("탈락"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("플레이어"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("다시 연결하는 중…"),
    "retry": MessageLookupByLibrary.simpleMessage("다시 시도"),
    "save": MessageLookupByLibrary.simpleMessage("저장"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage("곧 서버가 재시작됩니다"),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "서버를 이용할 수 없습니다. 연결을 시도하는 중입니다",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("설정"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "바위, 보, 가위보다 두 배 강하다",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("보"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage("바위를 이기고 가위에 진다"),
    "skinRock": MessageLookupByLibrary.simpleMessage("바위"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage("가위를 이기고 보에 진다"),
    "skinScissors": MessageLookupByLibrary.simpleMessage("가위"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage("보를 이기고 바위에 진다"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("전투"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("처치"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("가한 적중"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("받은 적중"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("생존"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("통계"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("다른 팀이 이겼습니다"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("우리 팀이 이겼습니다!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("튜토리얼"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "전리품 상자를 모으세요. 바위, 가위, 보가 들어 있어요",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage("왼쪽 아래를 드래그해 이동하세요"),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("튜토리얼 건너뛰기"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "보라색 손은 더 강해요. 도망치세요",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "필요한 수의 검을 먼저 모으면 승리해요",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "초록색 손은 나보다 약해요. 공격하세요",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("진동"),
    "watchAuto": MessageLookupByLibrary.simpleMessage("자동 카메라: 선두와 무작위 플레이어"),
    "watchNext": MessageLookupByLibrary.simpleMessage("다음 플레이어"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("이전 플레이어"),
    "watchShadows": MessageLookupByLibrary.simpleMessage("플레이어의 시야로 보기"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("전투를 이용할 수 없습니다"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("레이저"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage("일직선상의 모두를 맞히는 광선"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("단발"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage("목표를 향해 곧게 한 발"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("나선"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage("탄이 나선형으로 날아갑니다"),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("검"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "검이 주위를 회전합니다. 오른쪽 스틱으로 느려지는 방향을 정합니다",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("파동"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage("탄이 물결치며 날아갑니다"),
    "winner": MessageLookupByLibrary.simpleMessage("승자:"),
    "youLost": MessageLookupByLibrary.simpleMessage("패배했습니다!"),
    "youWon": MessageLookupByLibrary.simpleMessage("승리했습니다!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("내 차례"),
  };
}
