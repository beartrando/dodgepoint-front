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

  static String m2(error) => "错误：${error}";

  static String m3(count) => "玩家：${count}";

  static String m4(minutes, seconds) => "${minutes} 分 ${seconds} 秒";

  static String m5(count) => "参与者：${count}";

  static String m6(experience) => "经验：${experience}";

  static String m7(id) => "ID：${id}";

  static String m8(level) => "等级：${level}";

  static String m9(nickname) => "昵称：${nickname}";

  static String m10(rating) => "评分：${rating}";

  static String m11(seconds) => "（${seconds} 秒）";

  static String m12(eliminations) => "最佳战斗：${eliminations} 次击杀";

  static String m13(button) => "填满几排后会出现“${button}”按钮";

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
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage("武器攻击更强"),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("攻击速度"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage("武器攻击更频繁"),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("红心"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 生命"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("磁铁"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage("短时间内吸引奖励"),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("多重攻击"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage("每次攻击命中更多"),
    "bonusShield": MessageLookupByLibrary.simpleMessage("护盾"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("抵挡攻击"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("速度"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage("短时间内跑得更快"),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("奖励"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("未知奖励"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("强化"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage("武器威力 +1"),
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
    "error": m2,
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
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("排名"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("再玩一次"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("升级"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage("踩上去即可更换武器"),
    "historyDealt": MessageLookupByLibrary.simpleMessage("造成"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("淘汰"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("还没有战斗"),
    "historyParticipants": m5,
    "historyTaken": MessageLookupByLibrary.simpleMessage("承受"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("战斗记录"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("横屏"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("无法打开页面"),
    "loading": MessageLookupByLibrary.simpleMessage("加载中..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage("语言加载失败，请稍后重试。"),
    "matchFinished": MessageLookupByLibrary.simpleMessage("比赛结束"),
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
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID 已复制"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("复制 ID"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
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
    "secondsRemaining": m11,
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
    "sound": MessageLookupByLibrary.simpleMessage("声音"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("战斗"),
    "statsBest": m12,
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
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage("最先集齐所需数量的剑者获胜"),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage("绿色的手比你弱：进攻"),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("振动"),
    "watchNext": MessageLookupByLibrary.simpleMessage("下一位玩家"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("上一位玩家"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("战斗不可用"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("十字"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage("向前、向后及两侧射击"),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("双发"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage("两发平行射击"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("激光"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage("击中直线上所有人的光束"),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("火箭齐射"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage("追踪火箭"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("单发"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage("向目标直射一发"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("螺旋"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage("子弹呈螺旋状向外飞出"),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("散射"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage("扇形射出五发"),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("剑"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "剑围绕你旋转；右摇杆决定剑在哪个方向减速",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("三连发"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage("窄扇形射出三发"),
    "weaponWave": MessageLookupByLibrary.simpleMessage("波浪"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage("子弹呈波浪状飞行"),
    "winner": MessageLookupByLibrary.simpleMessage("获胜者："),
    "youLost": MessageLookupByLibrary.simpleMessage("你输了！"),
    "youWon": MessageLookupByLibrary.simpleMessage("你赢了！"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("轮到你了"),
  };
}
