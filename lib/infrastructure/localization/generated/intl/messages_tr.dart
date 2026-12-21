// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a tr locale. All the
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
  String get localeName => 'tr';

  static String m0(players, bots, size) =>
      "Oyuncular: ${players} · botlar: ${bots} · yer: ${size}";

  static String m1(error) => "Hata: ${error}";

  static String m2(count) => "Oyuncular: ${count}";

  static String m3(minutes, seconds) => "${minutes} dk ${seconds} sn";

  static String m4(count) => "Katılımcılar: ${count}";

  static String m5(experience) => "Deneyim: ${experience}";

  static String m6(id) => "Kimlik: ${id}";

  static String m7(level) => "Seviye: ${level}";

  static String m8(nickname) => "Takma ad: ${nickname}";

  static String m9(rating) => "Puan: ${rating}";

  static String m10(seconds) => "(${seconds} sn)";

  static String m11(eliminations) => "En iyi savaş: ${eliminations} eleme";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Hesabı sil"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("İptal"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Sil"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Bu cihazdaki oturumun ve e-postan silinecek. Oyun profili (takma ad, puan, savaş geçmişi) kalır, ancak artık seninle bağlantılı olmaz. Bu işlem geri alınamaz.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Hesap silinsin mi?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Hesap silindi"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Yok"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Menüye dön"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Savaş iptal edildi",
    ),
    "battleCreateNoBots": MessageLookupByLibrary.simpleMessage(
      "Botsuz oluştur",
    ),
    "battleCreateWithBots": MessageLookupByLibrary.simpleMessage(
      "Botlarla oluştur",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Katıl"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Savaş bitti veya dolu",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Şu anda savaş yok",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Özel savaşlar",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Savaşlar"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Savaş hazır, bir saniye.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Savaş: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Sunucu yanıt vermiyor. Lütfen tekrar dene",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("İzle"),
    "bonusArenaGrow": MessageLookupByLibrary.simpleMessage("Geniş arena"),
    "bonusArenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Arena duvarı uzaklaşır",
    ),
    "bonusArenaShrink": MessageLookupByLibrary.simpleMessage("Dar arena"),
    "bonusArenaShrinkInfo": MessageLookupByLibrary.simpleMessage(
      "Arena duvarı yaklaşır",
    ),
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Patlama"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Nişancı: patlayan atışlar, kılıç ustası: +1 kılıç",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Atış hızı"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Nişancı: daha hızlı atış, kılıç ustası: +1 kılıç",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Kalp"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("+1 can"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Mıknatıs"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre bonusları sana çeker",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Çoklu atış"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "Nişancı: daha çok mermi, kılıç ustası: +1 kılıç",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Kalkan"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("Darbeleri emer"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Hız"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre daha hızlı koş",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bilinmeyen bonus",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Güçlendirme"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage(
      "Nişancı: +1 atış, kılıç ustası: +1 kılıç",
    ),
    "cancelled": MessageLookupByLibrary.simpleMessage("İptal edildi"),
    "close": MessageLookupByLibrary.simpleMessage("Kapat"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Sunucu bağlantısı koptu",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage(
      "Çökme raporlarını gönder",
    ),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Oyuncu"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Savaş"),
    "draw": MessageLookupByLibrary.simpleMessage("Berabere"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Profili düzenle"),
    "effects": MessageLookupByLibrary.simpleMessage("Efektler"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Geçerli bir e-posta gir",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Gravatar e-postası"),
    "error": m1,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Sona kadar hayatta kaldı",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage(
      "Bağlantısı koptu",
    ),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Elendi"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Hareketsiz"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("Savaşta"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Ayrıldı"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Katılmadı"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Lobiye dön"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Almak için üstüne bas",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Elendin"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Oyun bitti"),
    "gamePlayers": m2,
    "gameRating": MessageLookupByLibrary.simpleMessage("Sıralama"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Tekrar oyna"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Silah değiştirmek için üstüne bas",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Verilen"),
    "historyDuration": m3,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Elenen"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Henüz savaş yok"),
    "historyParticipants": m4,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Alınan"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Savaş geçmişi"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("Sayfa açılamadı"),
    "loading": MessageLookupByLibrary.simpleMessage("Yükleniyor..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Dil yüklenemedi. Lütfen daha sonra tekrar dene.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Maç bitti"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 karakter: harf, rakam, _ ve -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Takma ad 3–16 karakter olmalı: harf, rakam, _ ve -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Takma ad"),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Sıra sende değil"),
    "play": MessageLookupByLibrary.simpleMessage("Oyna"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Tekrar oyna"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Antrenman"),
    "playWithAi": MessageLookupByLibrary.simpleMessage(
      "Yapay zekâya karşı oyna",
    ),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Gizlilik politikası",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m5,
    "profileId": m6,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage(
      "Kimlik kopyalandı",
    ),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Kimliği kopyala"),
    "profileLevel": m7,
    "profileNickname": m8,
    "profileRating": m9,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil kaydedildi"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Eleme"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Henüz veri yok"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("İsabet"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Alınan"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("elendi"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Oyuncu"),
    "retry": MessageLookupByLibrary.simpleMessage("Tekrar dene"),
    "save": MessageLookupByLibrary.simpleMessage("Kaydet"),
    "secondsRemaining": m10,
    "settings": MessageLookupByLibrary.simpleMessage("Ayarlar"),
    "sound": MessageLookupByLibrary.simpleMessage("Ses"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Savaşlar"),
    "statsBest": m11,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Elemeler"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Verilen isabet"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Alınan isabet"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Hayatta kalınan"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("İstatistikler"),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Titreşim"),
    "watchNext": MessageLookupByLibrary.simpleMessage("Sonraki oyuncu"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Önceki oyuncu"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Savaşa ulaşılamıyor",
    ),
    "weaponCross": MessageLookupByLibrary.simpleMessage("Haç"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage(
      "İleri, geri ve iki yana",
    ),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("İkili"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage(
      "İki paralel atış",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Lazer"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Hattaki herkesi vuran ışın",
    ),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("Roket yaylımı"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage(
      "Güdümlü roketler",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Tekli"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Hedefe doğru tek atış",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Atışlar spiral çizerek yayılır",
    ),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("Yelpaze"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage(
      "Beş atışlık yelpaze",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Kılıçlar"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Kılıçlar çevrende döner; sağ çubuk nerede yavaşlayacaklarını belirler",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("Üçlü"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage(
      "Dar yelpazede üç atış",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Dalga"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Atışlar dalga halinde uçar",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Kazanan:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Kaybettin!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Kazandın!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Sıra sende"),
  };
}
