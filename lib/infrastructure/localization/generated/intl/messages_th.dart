// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a th locale. All the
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
  String get localeName => 'th';

  static String m0(players, size) => "ผู้เล่น: ${players} · ที่นั่ง: ${size}";

  static String m1(name) => "ผู้ชนะ: ${name}";

  static String m2(count) => "+${count} ชีวิต";

  static String m3(count) => "ความเสียหายกระสุน +${count} ถาวร";

  static String m4(error) => "ข้อผิดพลาด: ${error}";

  static String m5(count) => "ผู้เล่น: ${count}";

  static String m6(minutes, seconds) => "${minutes} นาที ${seconds} วิ";

  static String m7(count) => "ผู้เข้าร่วม: ${count}";

  static String m8(experience) => "ประสบการณ์: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "เลเวล: ${level}";

  static String m11(nickname) => "ชื่อเล่น: ${nickname}";

  static String m12(rating) => "เรตติ้ง: ${rating}";

  static String m13(seconds) => "(${seconds} วิ)";

  static String m14(eliminations) =>
      "การต่อสู้ที่ดีที่สุด: กำจัด ${eliminations} คน";

  static String m15(button) =>
      "เติมให้เต็มหลายแถว แล้วปุ่ม “${button}” จะปรากฏ";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("ลบบัญชี"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("ยกเลิก"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("ลบ"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "การเข้าสู่ระบบบนอุปกรณ์นี้และอีเมลของคุณจะถูกลบ โปรไฟล์เกม (ชื่อเล่น เรตติ้ง ประวัติการต่อสู้) จะยังอยู่ แต่จะไม่เชื่อมโยงกับคุณอีกต่อไป การดำเนินการนี้ย้อนกลับไม่ได้",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("ลบบัญชีไหม?"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("ลบบัญชีแล้ว"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("ขยายตัว"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "คุณตัวใหญ่ขึ้นชั่วขณะ",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "มือและดาบแรงขึ้นสองเท่าชั่วขณะ",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "คุณไม่ได้รับความเสียหายชั่วขณะ",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("หมุน"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "มือและดาบหมุนเร็วขึ้นชั่วขณะ",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("อวาตาร์"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("ไม่มี"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("กลับไปที่เมนู"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("ฐานของคุณถูกทำลาย"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้ถูกยกเลิก",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("เข้าร่วม"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้จบแล้วหรือเต็มแล้ว",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "ขณะนี้ไม่มีการต่อสู้",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้ส่วนตัว",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("การต่อสู้"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้พร้อมแล้ว รอสักครู่",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้: Dodgepoint",
    ),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "เซิร์ฟเวอร์ไม่ตอบสนอง โปรดลองอีกครั้ง",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("รับชม"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("ระเบิด"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "กระสุนใหญ่ขึ้นสองเท่า นาน 10 วิ",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("พุ่งตัว"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "วิ่งเร็วขึ้น แม้ถอยหลัง",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("ความเร็วโจมตี"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "อาวุธโจมตีถี่ขึ้น",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("ความไว"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "โจมตีเร็วขึ้น 10% จนกว่าจะล้ม",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("หัวใจ"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("ล่องหน"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "ไม่มีใครเห็นคุณจนกว่าคุณจะโจมตี",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("แม่เหล็ก"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "ดึงโบนัสเข้าหาคุณชั่วขณะ",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("โจมตีหลายครั้ง"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 กระสุนต่อการยิง นาน 10 วิ",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("สัมผัส"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "เห็นทุกคนที่อยู่ใกล้ แม้ด้านหลัง",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("โล่"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "เกราะกว้างขึ้นชั่วคราว",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "กันการโจมตีได้หนึ่งครั้ง",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("ความเร็ว"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "วิ่งเร็วขึ้นชั่วขณะ",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("กับดัก"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "ใครเหยียบจะหยุดนิ่ง 2 วินาที",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("โบนัส"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "โบนัสที่ไม่รู้จัก",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("มุมมองกว้าง"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "มองเห็นกว้างขึ้นชั่วขณะ",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("เสริมพลัง"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("ยกเลิกแล้ว"),
    "close": MessageLookupByLibrary.simpleMessage("ปิด"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "การเชื่อมต่อกับเซิร์ฟเวอร์ขาดหาย",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage("ส่งรายงานข้อขัดข้อง"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("ผู้เล่น"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("การต่อสู้"),
    "draw": MessageLookupByLibrary.simpleMessage("เสมอ"),
    "editProfile": MessageLookupByLibrary.simpleMessage("แก้ไขโปรไฟล์"),
    "effects": MessageLookupByLibrary.simpleMessage("เอฟเฟกต์"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("กรอกอีเมลที่ถูกต้อง"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("อีเมลสำหรับ Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage("รอดจนจบ"),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage(
      "หลุดการเชื่อมต่อ",
    ),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("ตกรอบ"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("ไม่เคลื่อนไหว"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("กำลังต่อสู้"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("ออกแล้ว"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("ไม่ได้เข้าร่วม"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("กลับไปที่ล็อบบี้"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage("เหยียบเพื่อเก็บ"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("คุณตกรอบแล้ว"),
    "gameOver": MessageLookupByLibrary.simpleMessage("จบเกม"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("อันดับ"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("เล่นอีกครั้ง"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("อัปเกรด"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "เหยียบเพื่อเปลี่ยนอาวุธ",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("โจมตีโดน"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("กำจัดได้"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("ยังไม่มีการต่อสู้"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("ถูกโจมตี"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("ประวัติการต่อสู้"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("หน้าจอแนวนอน"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "เปิดหน้าเว็บไม่ได้",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("กำลังโหลด..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "โหลดภาษาไม่สำเร็จ โปรดลองใหม่ภายหลัง",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("จบแมตช์แล้ว"),
    "music": MessageLookupByLibrary.simpleMessage("เพลง"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("ปรับตามการต่อสู้"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("เงียบ"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("คงที่"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "รับชมการต่อสู้ครั้งถัดไปไหม",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "กำลังรอการต่อสู้ครั้งถัดไป…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 อักขระ: ตัวอักษร ตัวเลข _ และ -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "ชื่อเล่นต้องมี 3–16 อักขระ: ตัวอักษร ตัวเลข _ และ -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("ชื่อเล่น"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "ไม่มีอินเทอร์เน็ต กำลังพยายามเชื่อมต่อ",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("ยังไม่ใช่ตาของคุณ"),
    "play": MessageLookupByLibrary.simpleMessage("เล่น"),
    "playAgain": MessageLookupByLibrary.simpleMessage("เล่นอีกครั้ง"),
    "playTraining": MessageLookupByLibrary.simpleMessage("ฝึกซ้อม"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("เล่นกับ AI"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 ดาบ"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 กระดาษ"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 ค้อน"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 กรรไกร"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "นโยบายความเป็นส่วนตัว",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("โปรไฟล์"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("คัดลอก ID แล้ว"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("คัดลอก ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("บันทึกโปรไฟล์แล้ว"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("กำจัด"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("ยังไม่มีข้อมูล"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("โจมตีโดน"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("ถูกโจมตี"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("ตกรอบ"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("ผู้เล่น"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("กำลังเชื่อมต่อใหม่…"),
    "retry": MessageLookupByLibrary.simpleMessage("ลองใหม่"),
    "save": MessageLookupByLibrary.simpleMessage("บันทึก"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "เซิร์ฟเวอร์จะรีสตาร์ทเร็ว ๆ นี้",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "เซิร์ฟเวอร์ไม่พร้อมใช้งาน กำลังพยายามเชื่อมต่อ",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("ตั้งค่า"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "แรงกว่าค้อน กรรไกร และกระดาษสองเท่า",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("กระดาษ"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage("ชนะค้อน แพ้กรรไกร"),
    "skinRock": MessageLookupByLibrary.simpleMessage("ค้อน"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage("ชนะกรรไกร แพ้กระดาษ"),
    "skinScissors": MessageLookupByLibrary.simpleMessage("กรรไกร"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "ชนะกระดาษ แพ้ค้อน",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("การต่อสู้"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("การกำจัด"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("โจมตีโดน"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("ถูกโจมตี"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("รอดชีวิต"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("สถิติ"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("ทีมอื่นชนะ"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("ทีมของคุณชนะ!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("บทสอน"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "เก็บกล่องไอเทม: ข้างในมีค้อน กรรไกร และกระดาษ",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "ลากที่มุมล่างซ้ายเพื่อเคลื่อนที่",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("ข้ามบทสอน"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "มือสีม่วงแข็งแกร่งกว่า: หนีไป",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "ใครสะสมดาบครบก่อนเป็นผู้ชนะ",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "มือสีเขียวอ่อนกว่าคุณ: โจมตีเลย",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("การสั่น"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "กล้องอัตโนมัติ: ผู้นำและผู้เล่นแบบสุ่ม",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("ผู้เล่นถัดไป"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("ผู้เล่นก่อนหน้า"),
    "watchShadows": MessageLookupByLibrary.simpleMessage("มองผ่านสายตาผู้เล่น"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "การต่อสู้ไม่พร้อมใช้งาน",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("เลเซอร์"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "ลำแสงที่โดนทุกคนในแนว",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("นัดเดียว"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "ยิงตรงไปที่เป้าหมายหนึ่งนัด",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("เกลียว"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "กระสุนพุ่งเป็นเกลียว",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("ดาบ"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "ดาบหมุนรอบตัวคุณ แท่งควบคุมขวากำหนดจุดที่ดาบหมุนช้าลง",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("คลื่น"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "กระสุนพุ่งเป็นคลื่น",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("ผู้ชนะ:"),
    "youLost": MessageLookupByLibrary.simpleMessage("คุณแพ้!"),
    "youWon": MessageLookupByLibrary.simpleMessage("คุณชนะ!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("ตาของคุณ"),
  };
}
