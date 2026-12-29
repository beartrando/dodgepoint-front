// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a vi locale. All the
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
  String get localeName => 'vi';

  static String m0(players, size) => "Người chơi: ${players} · chỗ: ${size}";

  static String m1(name) => "Người thắng: ${name}";

  static String m2(count) => "+${count} mạng";

  static String m3(count) => "+${count} sát thương mỗi viên, vĩnh viễn";

  static String m4(error) => "Lỗi: ${error}";

  static String m5(count) => "Người chơi: ${count}";

  static String m6(minutes, seconds) => "${minutes} phút ${seconds} giây";

  static String m7(count) => "Người tham gia: ${count}";

  static String m8(experience) => "Kinh nghiệm: ${experience}";

  static String m9(id) => "ID: ${id}";

  static String m10(level) => "Cấp: ${level}";

  static String m11(nickname) => "Biệt danh: ${nickname}";

  static String m12(rating) => "Điểm hạng: ${rating}";

  static String m13(seconds) => "(${seconds} giây)";

  static String m14(eliminations) =>
      "Trận hay nhất: ${eliminations} lần hạ gục";

  static String m15(button) => "Lấp đầy vài hàng, nút “${button}” sẽ hiện ra";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("Xóa tài khoản"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("Hủy"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("Xóa"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "Thông tin đăng nhập trên thiết bị này và email của bạn sẽ bị xóa. Hồ sơ trò chơi (biệt danh, điểm hạng, lịch sử trận đấu) vẫn còn nhưng không còn liên kết với bạn. Không thể hoàn tác thao tác này.",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Xóa tài khoản?",
    ),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("Đã xóa tài khoản"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("Lớn lên"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage(
      "Bạn to hơn trong chốc lát",
    ),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "Tay và kiếm mạnh gấp đôi trong chốc lát",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Bạn không bị sát thương trong chốc lát",
    ),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("Xoay"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage(
      "Tay và kiếm xoay nhanh hơn trong chốc lát",
    ),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("Ảnh đại diện"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("Không có"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("Về menu"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage(
      "Căn cứ của bạn đã bị phá hủy",
    ),
    "battleCancelled": MessageLookupByLibrary.simpleMessage(
      "Trận đấu đã bị hủy",
    ),
    "battleJoin": MessageLookupByLibrary.simpleMessage("Tham gia"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage(
      "Trận đấu đã kết thúc hoặc đã đầy",
    ),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage(
      "Hiện không có trận đấu nào",
    ),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Trận đấu riêng",
    ),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("Trận đấu"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "Trận đấu đã sẵn sàng, chờ một chút.",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("Trận đấu: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chủ không phản hồi. Vui lòng thử lại",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("Xem"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("Vụ nổ"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage(
      "Đạn to gấp đôi trong 10 giây",
    ),
    "bonusDash": MessageLookupByLibrary.simpleMessage("Bứt tốc"),
    "bonusDashInfo": MessageLookupByLibrary.simpleMessage(
      "Chạy nhanh hơn, kể cả khi lùi",
    ),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("Tốc độ tấn công"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage(
      "Vũ khí tấn công thường xuyên hơn",
    ),
    "bonusHaste": MessageLookupByLibrary.simpleMessage("Nhanh tay"),
    "bonusHasteInfo": MessageLookupByLibrary.simpleMessage(
      "Đánh nhanh hơn 10% cho đến khi gục",
    ),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("Trái tim"),
    "bonusHeartInfo": m2,
    "bonusInvisibility": MessageLookupByLibrary.simpleMessage("Tàng hình"),
    "bonusInvisibilityInfo": MessageLookupByLibrary.simpleMessage(
      "Không ai thấy bạn cho đến khi bạn đánh",
    ),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("Nam châm"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage(
      "Hút phần thưởng trong một lúc",
    ),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("Đa đòn"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "+1 viên đạn mỗi lần bắn trong 10 giây",
    ),
    "bonusSense": MessageLookupByLibrary.simpleMessage("Giác quan"),
    "bonusSenseInfo": MessageLookupByLibrary.simpleMessage(
      "Thấy mọi người ở gần, kể cả sau lưng",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("Khiên"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage(
      "Giáp rộng hơn trong một lúc",
    ),
    "bonusShieldStrikeInfo": MessageLookupByLibrary.simpleMessage(
      "Đỡ một đòn đánh",
    ),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("Tốc độ"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage(
      "Chạy nhanh hơn trong một lúc",
    ),
    "bonusTrap": MessageLookupByLibrary.simpleMessage("Bẫy"),
    "bonusTrapInfo": MessageLookupByLibrary.simpleMessage(
      "Ai giẫm phải sẽ đứng yên 2 giây",
    ),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("Phần thưởng"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage(
      "Phần thưởng không xác định",
    ),
    "bonusView": MessageLookupByLibrary.simpleMessage("Tầm nhìn rộng"),
    "bonusViewInfo": MessageLookupByLibrary.simpleMessage(
      "Nhìn rộng hơn trong một lúc",
    ),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("Tăng cường"),
    "bonusWeaponBoostInfo": m3,
    "cancelled": MessageLookupByLibrary.simpleMessage("Đã hủy"),
    "close": MessageLookupByLibrary.simpleMessage("Đóng"),
    "connectionLost": MessageLookupByLibrary.simpleMessage(
      "Mất kết nối với máy chủ",
    ),
    "crashReports": MessageLookupByLibrary.simpleMessage("Gửi báo cáo sự cố"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("Người chơi"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("Trận đấu"),
    "draw": MessageLookupByLibrary.simpleMessage("Hòa"),
    "editProfile": MessageLookupByLibrary.simpleMessage("Sửa hồ sơ"),
    "effects": MessageLookupByLibrary.simpleMessage("Hiệu ứng"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("Nhập email hợp lệ"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Email cho Gravatar"),
    "error": m4,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage(
      "Sống sót đến cuối",
    ),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("Mất kết nối"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("Bị loại"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("Không hoạt động"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("Đang đấu"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("Đã rời"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("Không tham gia"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("Về sảnh"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage("Bước lên để nhặt"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("Bạn đã bị loại"),
    "gameOver": MessageLookupByLibrary.simpleMessage("Kết thúc"),
    "gamePlayers": m5,
    "gameRating": MessageLookupByLibrary.simpleMessage("Xếp hạng"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("Chơi lại"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("Nâng cấp"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage(
      "Bước lên để đổi vũ khí",
    ),
    "historyDealt": MessageLookupByLibrary.simpleMessage("Gây ra"),
    "historyDuration": m6,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("Đã loại"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage(
      "Chưa có trận đấu nào",
    ),
    "historyParticipants": m7,
    "historyTaken": MessageLookupByLibrary.simpleMessage("Nhận vào"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("Lịch sử trận đấu"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("Màn hình ngang"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Không mở được trang",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Đang tải..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "Không tải được ngôn ngữ. Vui lòng thử lại sau.",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("Trận đấu kết thúc"),
    "music": MessageLookupByLibrary.simpleMessage("Âm nhạc"),
    "musicAdaptive": MessageLookupByLibrary.simpleMessage("Thích ứng"),
    "musicSilence": MessageLookupByLibrary.simpleMessage("Im lặng"),
    "musicStatic": MessageLookupByLibrary.simpleMessage("Cố định"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage(
      "Xem trận đấu tiếp theo?",
    ),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage(
      "Đang chờ trận đấu tiếp theo…",
    ),
    "nicknameHint": MessageLookupByLibrary.simpleMessage(
      "3–16 ký tự: chữ cái, chữ số, _ và -",
    ),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "Biệt danh phải có 3–16 ký tự: chữ cái, chữ số, _ và -",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("Biệt danh"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "Không có internet, đang thử kết nối",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("Chưa đến lượt bạn"),
    "play": MessageLookupByLibrary.simpleMessage("Chơi"),
    "playAgain": MessageLookupByLibrary.simpleMessage("Chơi lại"),
    "playTraining": MessageLookupByLibrary.simpleMessage("Luyện tập"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("Chơi với AI"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 kiếm"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 bao"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 búa"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 kéo"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Chính sách quyền riêng tư",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Hồ sơ"),
    "profileExperience": m8,
    "profileId": m9,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("Đã sao chép ID"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("Sao chép ID"),
    "profileLevel": m10,
    "profileNickname": m11,
    "profileRating": m12,
    "profileSaved": MessageLookupByLibrary.simpleMessage("Đã lưu hồ sơ"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("Hạ gục"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("Chưa có dữ liệu"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("Đánh trúng"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("Bị trúng"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("bị loại"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("Người chơi"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("Đang kết nối lại…"),
    "retry": MessageLookupByLibrary.simpleMessage("Thử lại"),
    "save": MessageLookupByLibrary.simpleMessage("Lưu"),
    "secondsRemaining": m13,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "Máy chủ sẽ sớm khởi động lại",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "Máy chủ không khả dụng, đang thử kết nối",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Cài đặt"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage(
      "Mạnh gấp đôi búa, bao và kéo",
    ),
    "skinPaper": MessageLookupByLibrary.simpleMessage("Bao"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage(
      "Thắng búa, thua kéo",
    ),
    "skinRock": MessageLookupByLibrary.simpleMessage("Búa"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage("Thắng kéo, thua bao"),
    "skinScissors": MessageLookupByLibrary.simpleMessage("Kéo"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage(
      "Thắng bao, thua búa",
    ),
    "statsBattles": MessageLookupByLibrary.simpleMessage("Trận đấu"),
    "statsBest": m14,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("Số lần hạ gục"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("Số lần đánh trúng"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("Số lần bị trúng"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("Sống sót"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("Thống kê"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("Đội khác đã thắng"),
    "teamVictory": MessageLookupByLibrary.simpleMessage(
      "Đội của bạn đã thắng!",
    ),
    "tutorial": MessageLookupByLibrary.simpleMessage("Hướng dẫn"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "Nhặt hộp vật phẩm: bên trong có búa, kéo và bao",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage(
      "Kéo ở góc dưới bên trái để di chuyển",
    ),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("Bỏ qua hướng dẫn"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage(
      "Tay tím mạnh hơn: hãy chạy",
    ),
    "tutorialUpgrade": m15,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "Ai gom đủ số kiếm trước sẽ thắng",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage(
      "Tay xanh lá yếu hơn bạn: hãy tấn công",
    ),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("Rung"),
    "watchAuto": MessageLookupByLibrary.simpleMessage(
      "Camera tự động: người dẫn đầu và người chơi ngẫu nhiên",
    ),
    "watchNext": MessageLookupByLibrary.simpleMessage("Người chơi tiếp theo"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("Người chơi trước"),
    "watchShadows": MessageLookupByLibrary.simpleMessage(
      "Nhìn bằng mắt người chơi",
    ),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage(
      "Trận đấu không khả dụng",
    ),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("Laser"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage(
      "Tia trúng mọi người trên đường thẳng",
    ),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("Đơn"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage(
      "Một phát bắn thẳng vào mục tiêu",
    ),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("Xoắn ốc"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage("Đạn bay xoắn ốc"),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("Kiếm"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "Kiếm xoay quanh bạn; cần phải chọn nơi kiếm quay chậm lại",
    ),
    "weaponWave": MessageLookupByLibrary.simpleMessage("Sóng"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage(
      "Đạn bay theo hình sóng",
    ),
    "winner": MessageLookupByLibrary.simpleMessage("Người thắng:"),
    "youLost": MessageLookupByLibrary.simpleMessage("Bạn đã thua!"),
    "youWon": MessageLookupByLibrary.simpleMessage("Bạn đã thắng!"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("Lượt của bạn"),
  };
}
