// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a id locale. All the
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
  String get localeName => 'id';

  static String m0(players, size) => "Pemain: ${players} · tempat: ${size}";

  static String m1(name) => "Pemenang: ${name}";

  static String m2(count) => "+${count} nyawa";

  static String m3(count) => "+${count} kerusakan per tembakan, permanen";

  static String m4(error) => "Error: ${error}";

  static String m5(count) => "Pemain: ${count}";

  static String m6(minutes, seconds) => "${minutes} mnt ${seconds} dtk";

  static String m7(count) => "Peserta: ${count}";

  static String m8(experience) => "Pengalaman: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Level: ${level}";

  static String m11(nickname) => "Nama panggilan: ${nickname}";

  static String m12(rating) => "Peringkat: ${rating}";

  static String m13(seconds) => "(${seconds} dtk)";

  static String m14(eliminations) =>
      "Pertarungan terbaik: ${eliminations} eliminasi";

  static String m15(button) =>
      "Penuhi beberapa baris dan tombol “${button}” akan muncul";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Hapus akun"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Batal"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Hapus"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Akses masuk di perangkat ini dan emailmu akan dihapus. Profil game (nama panggilan, peringkat, riwayat pertarungan) tetap ada, tetapi tidak lagi terhubung denganmu. Tindakan ini tidak bisa dibatalkan.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("Hapus akun?"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Akun dihapus"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Pertumbuhan"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Kamu membesar untuk sementara",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Tangan dan pedang dua kali lebih kuat untuk sementara",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Kamu tidak terkena kerusakan untuk sementara",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Putaran"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Tangan dan pedangmu berputar lebih cepat untuk sementara",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Avatar"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Tidak ada"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Kembali ke menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("Markasmu hancur"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Pertarungan dibatalkan",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Gabung"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Pertarungan sudah selesai atau penuh",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Belum ada pertarungan saat ini",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Pertarungan privat",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Pertarungan"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Pertarungan siap, tunggu sebentar.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage(
      "Pertarungan: Dodgepoint",
    ),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Server tidak merespons. Coba lagi",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Tonton"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Ledakan"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Tembakan dua kali lebih besar selama 10 dtk",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Lari cepat"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Lari lebih cepat, bahkan mundur",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Kecepatan serangan"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Senjatamu menyerang lebih sering",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Kecepatan"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Menyerang 10% lebih cepat sampai gugur",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Hati"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Tak terlihat"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Tak ada yang melihatmu sampai kamu menyerang",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Magnet"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Menarik bonus untuk sementara",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Multiserangan"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 tembakan per serangan selama 10 dtk",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Naluri"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Lihat semua di dekatmu, bahkan di belakang",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Perisai"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Zirah lebih lebar sementara",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Menahan satu serangan",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Kecepatan"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Lari lebih cepat untuk sementara",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Jebakan"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Yang menginjak diam 2 detik",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Bonus"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Bonus tidak dikenal",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Pandangan luas"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Melihat lebih lebar untuk sementara",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Penguat"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Dibatalkan"),
    "close": MessageLookupByLibrary.simpleMessage("Tutup"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Koneksi ke server terputus",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage("Kirim laporan error"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Pemain"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Pertarungan"),
    "draw": MessageLookupByLibrary.simpleMessage("Seri"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Edit profil"),
    "effects": MessageLookupByLibrary.simpleMessage("Efek"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage(
      "Masukkan email yang valid",
    ),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email untuk Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Bertahan sampai akhir",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Terputus"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Tersingkir"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Diam"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("Bertarung"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Keluar"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Tidak bergabung"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Kembali ke lobi"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage(
      "Injak untuk mengambil",
    ),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Kamu tersingkir"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Permainan selesai"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Peringkat"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Main lagi"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Tingkatkan"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Injak untuk ganti senjata",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Diberikan"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Dieliminasi"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "Belum ada pertarungan",
    ),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Diterima"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Riwayat pertarungan"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Layar mendatar"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Halaman tidak bisa dibuka",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Memuat..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Gagal memuat bahasa. Coba lagi nanti.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage(
      "Pertandingan selesai",
    ),
    "music": MessageLookupByLibrary.simpleMessage("Musik"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Adaptif"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Hening"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Statis"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Tonton pertarungan berikutnya?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Menunggu pertarungan berikutnya…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 karakter: huruf, angka, _ dan -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Nama panggilan harus 3–16 karakter: huruf, angka, _ dan -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Nama panggilan"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Tidak ada internet, mencoba terhubung",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Bukan giliranmu"),
    "play": MessageLookupByLibrary.simpleMessage("Main"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Main lagi"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Latihan"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Main lawan AI"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 pedang"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 kertas"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 batu"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 gunting"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("Kebijakan privasi"),
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("ID disalin"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Salin ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Profil disimpan"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Eliminasi"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Belum ada data"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Serangan"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Diterima"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("gugur"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Pemain"),
    "reconnecting": MessageLookupByLibrary.simpleMessage(
      "Menyambungkan kembali…",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Coba lagi"),
    "save": MessageLookupByLibrary.simpleMessage("Simpan"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Server akan segera dimulai ulang",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Server tidak tersedia, mencoba terhubung",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Pengaturan"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Dua kali lebih kuat dari batu, kertas, dan gunting",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Kertas"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Mengalahkan batu, kalah dari gunting",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Batu"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage(
      "Mengalahkan gunting, kalah dari kertas",
    ),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Gunting"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Mengalahkan kertas, kalah dari batu",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Pertarungan"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Eliminasi"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage(
      "Serangan diberikan",
    ),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Serangan diterima"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Bertahan"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Statistik"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Tim lain menang"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("Tim kamu menang!"),
    "tutorial": MessageLookupByLibrary.simpleMessage("Tutorial"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Kumpulkan kotak jarahan: isinya batu, gunting, dan kertas",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Geser di kiri bawah untuk bergerak",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Lewati tutorial"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Tangan ungu lebih kuat: lari",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Yang pertama mengumpulkan cukup pedang menang",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Tangan hijau lebih lemah darimu: serang",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Getaran"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Kamera otomatis: pemimpin dan pemain acak",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Pemain berikutnya"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Pemain sebelumnya"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Lihat dari mata pemain",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Pertarungan tidak tersedia",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Sinar yang mengenai semua di jalurnya",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Tunggal"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Satu tembakan lurus ke target",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Spiral"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage(
      "Tembakan melaju spiral",
    ),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Pedang"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Pedang berputar di sekelilingmu; stik kanan mengatur di mana pedang melambat",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Gelombang"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Tembakan melaju bergelombang",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Pemenang:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Kamu kalah!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Kamu menang!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Giliranmu"),
  };
}
