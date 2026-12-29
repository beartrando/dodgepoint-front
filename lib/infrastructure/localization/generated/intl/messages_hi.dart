// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a hi locale. All the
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
  String get localeName => 'hi';

  static String m0(players, size) => "खिलाड़ी: ${players} · जगह: ${size}";

  static String m1(name) => "विजेता: ${name}";

  static String m2(count) => "+${count} जान";

  static String m3(count) => "हर शॉट का नुकसान +${count}, हमेशा के लिए";

  static String m4(error) => "गड़बड़ी: ${error}";

  static String m5(count) => "खिलाड़ी: ${count}";

  static String m6(minutes, seconds) => "${minutes} मि॰ ${seconds} से॰";

  static String m7(count) => "प्रतिभागी: ${count}";

  static String m8(experience) => "अनुभव: ${experience}";

  static String m9(id) => "आईडी: ${id}";

  static String m10(level) => "लेवल: ${level}";

  static String m11(nickname) => "उपनाम: ${nickname}";

  static String m12(rating) => "रेटिंग: ${rating}";

  static String m13(seconds) => "(${seconds} से॰)";

  static String m14(eliminations) => "सबसे अच्छा मुकाबला: ${eliminations} किल";

  static String m15(button) => "कई पंक्तियाँ भरें, “${button}” बटन दिखेगा";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("खाता मिटाएँ"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("रद्द करें"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("मिटाएँ"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "इस डिवाइस पर आपका साइन-इन और आपका ईमेल मिटा दिया जाएगा। गेम प्रोफ़ाइल (उपनाम, रेटिंग, मुकाबलों का इतिहास) बनी रहेगी, लेकिन आपसे जुड़ी नहीं रहेगी। इसे वापस नहीं लाया जा सकता।",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("खाता मिटाएँ?"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage(
      "खाता मिटा दिया गया",
    ),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("बढ़त"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर आप बड़े हो जाते हैं",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर हाथ और तलवारें दोगुनी ताकतवर",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर आपको नुकसान नहीं होता",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("घुमाव"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर हाथ और तलवारें तेज़ घूमती हैं",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("अवतार"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("कोई नहीं"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("मेन्यू पर लौटें"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "आपका बेस नष्ट हो गया",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("मुकाबला रद्द हुआ"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("शामिल हों"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "मुकाबला खत्म हो गया या भर गया है",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "अभी कोई मुकाबला नहीं चल रहा",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "निजी मुकाबले",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("मुकाबले"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "मुकाबला तैयार है, थोड़ा इंतज़ार करें।",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("मुकाबला: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "सर्वर जवाब नहीं दे रहा है। फिर से कोशिश करें",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("देखें"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("धमाका"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "10 सेकंड तक शॉट दोगुने बड़े",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("दौड़"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "तेज़ दौड़ें, उल्टा चलते हुए भी",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("हमले की रफ़्तार"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "हथियार ज़्यादा बार वार करता है",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("फुर्ती"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "गिरने तक 10% तेज़ वार करें",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("दिल"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("अदृश्यता"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "जब तक आप वार न करें, कोई आपको नहीं देखता",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("चुंबक"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर बोनस आपकी ओर खींचता है",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("मल्टी-अटैक"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "10 सेकंड तक हर बार +1 शॉट",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("आभास"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "पास के सभी को देखें, पीछे वालों को भी",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("ढाल"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ समय के लिए कवच चौड़ा",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "एक वार से बचाता है",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("रफ़्तार"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर तेज़ दौड़ें",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("जाल"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "जो इस पर कदम रखे, 2 सेकंड रुक जाता है",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("बोनस"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("अनजान बोनस"),
    "bonusView": MessageLookupByLibrary.simpleMessage("चौड़ी नज़र"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "कुछ देर तक ज़्यादा चौड़ा देखें",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("बूस्ट"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("रद्द"),
    "close": MessageLookupByLibrary.simpleMessage("बंद करें"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "सर्वर से कनेक्शन टूट गया",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage("क्रैश रिपोर्ट भेजें"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("खिलाड़ी"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("मुकाबला"),
    "draw": MessageLookupByLibrary.simpleMessage("ड्रॉ"),
    "editProfile": MessageLookupByLibrary.simpleMessage("प्रोफ़ाइल बदलें"),
    "effects": MessageLookupByLibrary.simpleMessage("इफ़ेक्ट"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("सही ईमेल डालें"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Gravatar के लिए ईमेल"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "अंत तक टिके रहे",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("कनेक्शन टूटा"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("बाहर"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("निष्क्रिय"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("मुकाबले में"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("चले गए"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("शामिल नहीं हुए"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("लॉबी में लौटें"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "उठाने के लिए इस पर चढ़ें",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("आप बाहर हो गए"),
    "gameOver": MessageLookupByLibrary.simpleMessage("खेल खत्म"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("रैंकिंग"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("फिर से खेलें"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("अपग्रेड"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "हथियार बदलने के लिए इस पर चढ़ें",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("किए"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("बाहर किए"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "अभी कोई मुकाबला नहीं",
    ),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("झेले"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("मुकाबलों का इतिहास"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("आड़ी स्क्रीन"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("पेज नहीं खुल सका"),
    "loading": MessageLookupByLibrary.simpleMessage("लोड हो रहा है..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "भाषा लोड नहीं हो सकी। बाद में फिर से कोशिश करें।",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("मैच खत्म"),
    "music": MessageLookupByLibrary.simpleMessage("संगीत"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("अनुकूली"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("मौन"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("स्थिर"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "अगला मुकाबला देखें?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "अगले मुकाबले का इंतज़ार…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 वर्ण: अक्षर, अंक, _ और -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "उपनाम में 3–16 वर्ण होने चाहिए: अक्षर, अंक, _ और -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("उपनाम"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "इंटरनेट नहीं है, कनेक्ट करने की कोशिश जारी है",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("आपकी बारी नहीं है"),
    "play": MessageLookupByLibrary.simpleMessage("खेलें"),
    "playAgain": MessageLookupByLibrary.simpleMessage("फिर से खेलें"),
    "playTraining": MessageLookupByLibrary.simpleMessage("अभ्यास"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("एआई के साथ खेलें"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 तलवार"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 कागज़"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 पत्थर"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 कैंची"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("निजता नीति"),
    "profile": MessageLookupByLibrary.simpleMessage("प्रोफ़ाइल"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("आईडी कॉपी हो गई"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("आईडी कॉपी करें"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("प्रोफ़ाइल सेव हो गई"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("किल"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("अभी कोई डेटा नहीं"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("वार"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("झेले"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("बाहर"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("खिलाड़ी"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "फिर से कनेक्ट हो रहा है…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("फिर से कोशिश करें"),
    "save": MessageLookupByLibrary.simpleMessage("सेव करें"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "सर्वर जल्द ही रीस्टार्ट होगा",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "सर्वर उपलब्ध नहीं है, कनेक्ट करने की कोशिश जारी है",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("सेटिंग"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "पत्थर, कागज़ और कैंची से दोगुनी ताकतवर",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("कागज़"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "पत्थर को हराता है, कैंची से हारता है",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("पत्थर"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "कैंची को हराता है, कागज़ से हारता है",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("कैंची"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "कागज़ को हराती है, पत्थर से हारती है",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("मुकाबले"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("किल"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("किए गए वार"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("झेले गए वार"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("टिके रहे"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("आँकड़े"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("दूसरी टीम जीत गई"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("आपकी टीम जीत गई!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("ट्यूटोरियल"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "लूट बॉक्स इकट्ठा करें: इनमें पत्थर, कागज़ और कैंची हैं",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "चलने के लिए नीचे बाईं ओर उंगली खींचें",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("ट्यूटोरियल छोड़ें"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "बैंगनी हाथ ज़्यादा ताकतवर हैं: भागें",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "जो पहले पर्याप्त तलवारें जुटाए, वही जीतता है",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "हरे हाथ आपसे कमज़ोर हैं: हमला करें",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("कंपन"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "स्वचालित कैमरा: लीडर और यादृच्छिक खिलाड़ी",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("अगला खिलाड़ी"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("पिछला खिलाड़ी"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "खिलाड़ी की नज़र से देखें",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "मुकाबला उपलब्ध नहीं है",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("लेज़र"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "सीध में आने वाले सभी को लगने वाली किरण",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("सिंगल"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "निशाने पर सीधा एक शॉट",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("स्पाइरल"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "शॉट घूमते हुए उड़ता है",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("तलवारें"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "तलवारें आपके चारों ओर घूमती हैं; दाईं स्टिक तय करती है कि वे कहाँ धीमी हों",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("लहर"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "शॉट लहर की तरह उड़ता है",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("विजेता:"),
    "youLost": MessageLookupByLibrary.simpleMessage("आप हार गए!"),
    "youWon": MessageLookupByLibrary.simpleMessage("आप जीत गए!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("आपकी बारी"),
  };
}
