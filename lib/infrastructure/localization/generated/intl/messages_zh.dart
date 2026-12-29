// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh locale. All the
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
  String get localeName => 'zh';

  static String m0(players, size) => "玩家：${players} · 席位：${size}";

  static String m1(name) => "获胜者：${name}";

  static String m2(count) => "+${count} 生命";

  static String m3(count) => "子弹伤害+${count},永久";

  static String m4(error) => "错误：${error}";

  static String m5(count) => "玩家：${count}";

  static String m6(minutes, seconds) => "${minutes} 分 ${seconds} 秒";

  static String m7(count) => "参与者：${count}";

  static String m8(experience) => "经验：${experience}";

  static String m9(id) => "ID：${id}";

  static String m10(level) => "等级：${level}";

  static String m11(nickname) => "昵称：${nickname}";

  static String m12(rating) => "评分：${rating}";

  static String m13(seconds) => "（${seconds} 秒）";

  static String m14(eliminations) => "最佳战斗：${eliminations} 次击杀";

  static String m15(button) => "填满几排后会出现“${button}”按钮";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("删除账号"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("删除"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "你在此设备上的登录信息和邮箱将被删除。游戏资料（昵称、评分、战斗记录）会保留，但不再与你关联。此操作无法撤销。",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("删除账号？"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("账号已删除"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("变大"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage("一段时间内体型变大"),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage("一段时间内手和剑的力量翻倍"),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage("一段时间内不受伤害"),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("旋转"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage("手和剑在一段时间内转得更快"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("头像"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("无"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("返回菜单"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("你的基地被摧毁了"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("战斗已取消"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("加入"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage("战斗已结束或已满员"),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage("当前没有战斗"),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage("私人战斗"),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("战斗"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage("战斗已就绪，请稍候。"),
    "battleTitle": MessageLookupByLibrary.simpleMessage("战斗：Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage("服务器无响应，请重试"),
    "battleWatch": MessageLookupByLibrary.simpleMessage("观战"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("爆炸"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage("10秒内子弹变大一倍"),
    "bonusDash": MessageLookupByLibrary.simpleMessage("冲刺"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage("跑得更快,后退也不减速"),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("攻击速度"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage("武器攻击更频繁"),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("迅捷"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage("出手快10%,直到倒下"),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("红心"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("隐身"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage("出手之前没人看得见你"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("磁铁"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage("短时间内吸引奖励"),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("多重攻击"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage("10秒内每次射击+1发子弹"),
    "bonusSense": MessageLookupByLibrary.simpleMessage("感知"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage("看见附近所有人,包括身后"),
    "bonusShield": MessageLookupByLibrary.simpleMessage("护盾"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("护甲暂时变宽"),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage("抵挡一次攻击"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("速度"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage("短时间内跑得更快"),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("陷阱"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage("踩中者停住2秒"),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("奖励"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("未知奖励"),
    "bonusView": MessageLookupByLibrary.simpleMessage("广角视野"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage("短时间内看得更宽"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("强化"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "close": MessageLookupByLibrary.simpleMessage("关闭"),
    "connectionLost": MessageLookupByLibrary.simpleMessage("与服务器的连接已断开"),
    "crashReports": MessageLookupByLibrary.simpleMessage("发送崩溃报告"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("玩家"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("战斗"),
    "draw": MessageLookupByLibrary.simpleMessage("平局"),
    "editProfile": MessageLookupByLibrary.simpleMessage("编辑资料"),
    "effects": MessageLookupByLibrary.simpleMessage("音效"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("请输入有效的邮箱"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Gravatar 邮箱"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage("存活到最后"),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("已断线"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("已淘汰"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("挂机"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("战斗中"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("已离开"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("未加入"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("返回大厅"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage("踩上去即可拾取"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("你已出局"),
    "gameOver": MessageLookupByLibrary.simpleMessage("游戏结束"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("排名"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("再玩一次"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("升级"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage("踩上去即可更换武器"),
    "historyDealt": MessageLookupByLibrary.simpleMessage("造成"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("淘汰"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("还没有战斗"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("承受"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("战斗记录"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("横屏"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("无法打开页面"),
    "loading": MessageLookupByLibrary.simpleMessage("加载中..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage("语言加载失败，请稍后重试。"),
    "matchFinished": MessageLookupByLibrary.simpleMessage("比赛结束"),
    "music": MessageLookupByLibrary.simpleMessage("音乐"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("自适应"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("静音"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("固定"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage("观看下一场战斗？"),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage("正在等待下一场战斗…"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 个字符：字母、数字、_ 和 -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "昵称须为 3–16 个字符：字母、数字、_ 和 -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("昵称"),
    "noInternet": MessageLookupByLibrary.simpleMessage("没有网络，正在尝试连接"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("还没轮到你"),
    "play": MessageLookupByLibrary.simpleMessage("开始游戏"),
    "playAgain": MessageLookupByLibrary.simpleMessage("再玩一次"),
    "playTraining": MessageLookupByLibrary.simpleMessage("训练"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("与 AI 对战"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 剑"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 布"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 石头"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 剪刀"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("隐私政策"),
    "profile": MessageLookupByLibrary.simpleMessage("个人资料"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID 已复制"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("复制 ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("资料已保存"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("击杀"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("命中"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("被击中"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("出局"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("玩家"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("正在恢复连接…"),
    "retry": MessageLookupByLibrary.simpleMessage("重试"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage("服务器即将重启"),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage("服务器不可用，正在尝试连接"),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage("威力是石头、剪刀、布的两倍"),
    "skinPaper": MessageLookupByLibrary.simpleMessage("布"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage("赢石头，输给剪刀"),
    "skinRock": MessageLookupByLibrary.simpleMessage("石头"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage("赢剪刀，输给布"),
    "skinScissors": MessageLookupByLibrary.simpleMessage("剪刀"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage("赢布，输给石头"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("战斗"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("击杀"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("命中次数"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("被击中次数"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("存活"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("统计"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("其他队伍获胜"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("你的队伍获胜！"),
    "tutorial": MessageLookupByLibrary.simpleMessage("教程"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage("收集战利品箱：里面有石头、剪刀和布"),
    "tutorialMove": MessageLookupByLibrary.simpleMessage("在左下方拖动即可移动"),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("跳过教程"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage("紫色的手比你强：快跑"),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage("最先集齐所需数量的剑者获胜"),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage("绿色的手比你弱：进攻"),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("振动"),
    "watchAuto": MessageLookupByLibrary.simpleMessage("自动镜头：领先者与随机玩家"),
    "watchNext": MessageLookupByLibrary.simpleMessage("下一位玩家"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("上一位玩家"),
    "watchShadows": MessageLookupByLibrary.simpleMessage("以玩家视角观看"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("战斗不可用"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("激光"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage("击中直线上所有人的光束"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("单发"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage("向目标直射一发"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("螺旋"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage("子弹呈螺旋飞行"),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("剑"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "剑围绕你旋转；右摇杆决定剑在哪个方向减速",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("波浪"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage("子弹呈波浪飞行"),
    "winner": MessageLookupByLibrary.simpleMessage("获胜者："),
    "youLost": MessageLookupByLibrary.simpleMessage("你输了！"),
    "youWon": MessageLookupByLibrary.simpleMessage("你赢了！"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("轮到你了"),
  };
}
