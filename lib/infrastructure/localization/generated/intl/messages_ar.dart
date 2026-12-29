// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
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
  String get localeName => 'ar';

  static String m0(players, size) => "اللاعبون: ${players} · المقاعد: ${size}";

  static String m1(name) => "الفائز: ${name}";

  static String m2(count) => "الأرواح: +${count}";

  static String m3(count) => "+${count} ضرر لكل طلقة، دائمًا";

  static String m4(error) => "خطأ: ${error}";

  static String m5(count) => "اللاعبون: ${count}";

  static String m6(minutes, seconds) => "${minutes} د ${seconds} ث";

  static String m7(count) => "المشاركون: ${count}";

  static String m8(experience) => "الخبرة: ${experience}";

  static String m9(id) => "المعرّف: ${id}";

  static String m10(level) => "المستوى: ${level}";

  static String m11(nickname) => "اللقب: ${nickname}";

  static String m12(rating) => "التقييم: ${rating}";

  static String m13(seconds) => "(${seconds} ث)";

  static String m14(eliminations) => "أفضل معركة، الإقصاءات: ${eliminations}";

  static String m15(button) => "املأ عدة صفوف ليظهر زر «${button}»";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("حذف الحساب"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("حذف"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "سيُحذف تسجيل دخولك على هذا الجهاز وبريدك الإلكتروني. سيبقى ملف اللعبة (اللقب والتقييم وسجل المعارك) لكنه لن يعود مرتبطًا بك. لا يمكن التراجع عن هذا الإجراء.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "هل تريد حذف الحساب؟",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("تم حذف الحساب"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("نمو"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage("يكبر حجمك لفترة"),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "الأيدي والسيوف أقوى مرتين لفترة",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "لا تتلقى ضررًا لفترة",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("دوران"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "تدور يداك وسيوفك أسرع لفترة",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("الصورة الرمزية"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("بدون"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("العودة إلى القائمة"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("تم تدمير قاعدتك"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("أُلغيت المعركة"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("انضم"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "انتهت المعركة أو اكتملت",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد معارك الآن",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "المعارك الخاصة",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("المعارك"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "المعركة جاهزة، انتظر لحظة.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("المعركة: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "الخادم لا يستجيب. حاول مرة أخرى",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("شاهد"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("انفجار"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "الطلقات أكبر بمرتين لمدة 10 ثوانٍ",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("اندفاع"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "تركض أسرع، حتى إلى الخلف",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("سرعة الهجوم"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "سلاحك يضرب بوتيرة أسرع",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("سرعة الضرب"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "تضرب أسرع بنسبة 10% حتى تسقط",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("قلب"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("اختفاء"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "لا يراك أحد حتى تضرب",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("مغناطيس"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "يجذب المكافآت إليك لفترة",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("هجوم متعدد"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 طلقة لكل هجوم لمدة 10 ثوانٍ",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("حدس"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "ترى كل من بقربك، حتى خلفك",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("درع"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("درع أوسع لفترة"),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "يحمي من ضربة واحدة",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("السرعة"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage("اركض أسرع لفترة"),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("فخ"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "من يدوس عليه يتوقف ثانيتين",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("مكافأة"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "مكافأة غير معروفة",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("رؤية واسعة"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "ترى أوسع لبعض الوقت",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("تعزيز"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("أُلغيت"),
    "close": MessageLookupByLibrary.simpleMessage("إغلاق"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "انقطع الاتصال بالخادم",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "إرسال تقارير الأعطال",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("اللاعب"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("المعركة"),
    "draw": MessageLookupByLibrary.simpleMessage("تعادل"),
    "editProfile": MessageLookupByLibrary.simpleMessage("تعديل الملف الشخصي"),
    "effects": MessageLookupByLibrary.simpleMessage("المؤثرات"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدًا إلكترونيًا صالحًا",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني لـ Gravatar",
    ),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "نجا حتى النهاية",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("انقطع الاتصال"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("تم إقصاؤه"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("خامل"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("في المعركة"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("غادر"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("لم ينضم"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage(
      "العودة إلى الردهة",
    ),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "قف عليها لالتقاطها",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage(
      "لقد خرجت من المعركة",
    ),
    "gameOver": MessageLookupByLibrary.simpleMessage("انتهت اللعبة"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("الترتيب"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("العب مجددًا"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("ترقية"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "قف عليه لتبديل السلاح",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("الموجّهة"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("تم إقصاؤهم"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("لا توجد معارك بعد"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("المتلقاة"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("سجل المعارك"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("شاشة أفقية"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("تعذّر فتح الصفحة"),
    "loading": MessageLookupByLibrary.simpleMessage("جارٍ التحميل..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل اللغة. حاول لاحقًا.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("انتهت المباراة"),
    "music": MessageLookupByLibrary.simpleMessage("الموسيقى"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("متكيفة"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("صمت"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("ثابتة"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "هل تريد مشاهدة المعركة التالية؟",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "في انتظار المعركة التالية…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 رمزًا: أحرف وأرقام و _ و -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "يجب أن يتكون اللقب من 3–16 رمزًا: أحرف وأرقام و _ و -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("اللقب"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد إنترنت، نحاول الاتصال",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("ليس دورك"),
    "play": MessageLookupByLibrary.simpleMessage("العب"),
    "playAgain": MessageLookupByLibrary.simpleMessage("العب مجددًا"),
    "playTraining": MessageLookupByLibrary.simpleMessage("تدريب"),
    "playWithAi": MessageLookupByLibrary.simpleMessage(
      "العب ضد الذكاء الاصطناعي",
    ),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 سيف"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 ورقة"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 حجر"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 مقص"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("سياسة الخصوصية"),
    "profile": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("تم نسخ المعرّف"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("نسخ المعرّف"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("تم حفظ الملف الشخصي"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("الإقصاءات"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("لا توجد بيانات بعد"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("الإصابات"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("المتلقاة"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("خرج"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("اللاعب"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "جارٍ استعادة الاتصال…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "save": MessageLookupByLibrary.simpleMessage("حفظ"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "سيُعاد تشغيل الخادم قريبًا",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "الخادم غير متاح، نحاول الاتصال",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("الإعدادات"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "أقوى مرتين من الحجر والورقة والمقص",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("ورقة"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "تغلب الحجر وتخسر أمام المقص",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("حجر"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "يغلب المقص ويخسر أمام الورقة",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("مقص"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "يغلب الورقة ويخسر أمام الحجر",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("المعارك"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("الإقصاءات"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("الإصابات الموجّهة"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("الإصابات المتلقاة"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("النجاة"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("الإحصاءات"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("فاز فريق آخر"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("فاز فريقك!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("التدريب التعليمي"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "اجمع صناديق الغنائم: فيها حجر وورقة ومقص",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "اسحب في أسفل اليسار للتحرك",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage(
      "تخطي التدريب التعليمي",
    ),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "الأيدي البنفسجية أقوى: اهرب",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "يفوز أول من يجمع العدد المطلوب من السيوف",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "الأيدي الخضراء أضعف من يديك: هاجمها",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("ضد"),
    "vibration": MessageLookupByLibrary.simpleMessage("الاهتزاز"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "كاميرا تلقائية: المتصدر ولاعبون عشوائيون",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("اللاعب التالي"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("اللاعب السابق"),
    "watchShadows": MessageLookupByLibrary.simpleMessage("الرؤية بعيني اللاعب"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "المعركة غير متاحة",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("ليزر"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "شعاع يصيب كل من على خطه",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("مفرد"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "طلقة واحدة مباشرة نحو الهدف",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("حلزون"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "تطير الطلقة بشكل حلزوني",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("سيوف"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "تدور السيوف حولك؛ وتحدد العصا اليمنى أين تتباطأ",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("موجة"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "تطير الطلقة على شكل موجة",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("الفائز:"),
    "youLost": MessageLookupByLibrary.simpleMessage("لقد خسرت!"),
    "youWon": MessageLookupByLibrary.simpleMessage("لقد فزت!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("دورك"),
  };
}
