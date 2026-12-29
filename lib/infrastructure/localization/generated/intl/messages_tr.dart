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

  static String m0(players, size) => "Oyuncular: ${players} · yer: ${size}";

  static String m1(name) => "Kazanan: ${name}";

  static String m2(count) => "+${count} can";

  static String m3(count) => "Mermi hasarı +${count}, kalıcı";

  static String m4(error) => "Hata: ${error}";

  static String m5(count) => "Oyuncular: ${count}";

  static String m6(minutes, seconds) => "${minutes} dk ${seconds} sn";

  static String m7(count) => "Katılımcılar: ${count}";

  static String m8(experience) => "Deneyim: ${experience}";

  static String m9(id) => "Kimlik: ${id}";

  static String m10(level) => "Seviye: ${level}";

  static String m11(nickname) => "Takma ad: ${nickname}";

  static String m12(rating) => "Puan: ${rating}";

  static String m13(seconds) => "(${seconds} sn)";

  static String m14(eliminations) => "En iyi savaş: ${eliminations} eleme";

  static String m15(button) =>
      "Birkaç sırayı doldur, “${button}” düğmesi çıkar";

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
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Büyüme"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage("Bir süre büyürsün"),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Eller ve kılıçlar bir süre iki kat güçlü",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre hasar almazsın",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Dönüş"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Ellerin ve kılıçların bir süre daha hızlı döner",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Yok"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Menüye dön"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("Üssün yok edildi"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Savaş iptal edildi",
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
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Patlama"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Mermiler 10 sn boyunca iki kat büyük",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Atılma"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Geri giderken bile daha hızlı koş",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Saldırı hızı"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Silahın daha sık vurur",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Çabukluk"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Düşene kadar %10 daha hızlı vur",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Kalp"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Görünmezlik"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Vurana kadar kimse seni görmez",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Mıknatıs"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre bonusları sana çeker",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Çoklu saldırı"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "10 sn boyunca atış başına +1 mermi",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Sezgi"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Yakındaki herkesi gör, arkandakileri bile",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Kalkan"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süreliğine daha geniş zırh",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Bir darbeden korur",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Hız"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre daha hızlı koş",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Tuzak"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Basan 2 saniye yerinde kalır",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bilinmeyen bonus",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Geniş görüş"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Bir süre daha geniş gör",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Güçlendirme"),
    "bonusWeaponBoostInfo": m3,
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
    "error": m4,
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
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Sıralama"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Tekrar oyna"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Yükselt"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Silah değiştirmek için üstüne bas",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Verilen"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Elenen"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("Henüz savaş yok"),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Alınan"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Savaş geçmişi"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Yatay ekran"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("Sayfa açılamadı"),
    "loading": MessageLookupByLibrary.simpleMessage("Yükleniyor..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Dil yüklenemedi. Lütfen daha sonra tekrar dene.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Maç bitti"),
    "music": MessageLookupByLibrary.simpleMessage("Müzik"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Uyarlanabilir"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Sessiz"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Sabit"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Sonraki savaşı izle?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Sonraki savaş bekleniyor…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 karakter: harf, rakam, _ ve -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Takma ad 3–16 karakter olmalı: harf, rakam, _ ve -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Takma ad"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "İnternet yok, bağlanmaya çalışılıyor",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Sıra sende değil"),
    "play": MessageLookupByLibrary.simpleMessage("Oyna"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Tekrar oyna"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Antrenman"),
    "playWithAi": MessageLookupByLibrary.simpleMessage(
      "Yapay zekâya karşı oyna",
    ),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 kılıç"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 kâğıt"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 taş"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 makas"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Gizlilik politikası",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage(
      "Kimlik kopyalandı",
    ),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Kimliği kopyala"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil kaydedildi"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Eleme"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Henüz veri yok"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("İsabet"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Alınan"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("elendi"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Oyuncu"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Yeniden bağlanılıyor…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Tekrar dene"),
    "save": MessageLookupByLibrary.simpleMessage("Kaydet"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Sunucu birazdan yeniden başlatılacak",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Sunucuya ulaşılamıyor, bağlanmaya çalışılıyor",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Ayarlar"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Taş, kâğıt ve makastan iki kat güçlü",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Kâğıt"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Taşı yener, makasa yenilir",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Taş"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Makası yener, kâğıda yenilir",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Makas"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Kâğıdı yener, taşa yenilir",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Savaşlar"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Elemeler"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Verilen isabet"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Alınan isabet"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Hayatta kalınan"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("İstatistikler"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage(
      "Başka bir takım kazandı",
    ),
    "teamVictory": MessageLookupByLibrary.simpleMessage("Takımın kazandı!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("Eğitim"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Ganimet kutularını topla: içlerinde taş, kağıt ve makas var",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Hareket etmek için sol altta sürükle",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Eğitimi atla"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Mor eller daha güçlü: kaç",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Yeterli kılıcı ilk toplayan kazanır",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Yeşil eller seninkilerden zayıf: saldır",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Titreşim"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Otomatik kamera: lider ve rastgele oyuncular",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Sonraki oyuncu"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Önceki oyuncu"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Oyuncunun gözünden gör",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Savaşa ulaşılamıyor",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Lazer"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Hattaki herkesi vuran ışın",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Tekli"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Hedefe doğru tek atış",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Mermi spiral çizerek uçar",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Kılıçlar"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Kılıçlar çevrende döner; sağ çubuk nerede yavaşlayacaklarını belirler",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Dalga"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Mermi dalga halinde uçar",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Kazanan:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Kaybettin!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Kazandın!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Sıra sende"),
  };
}
