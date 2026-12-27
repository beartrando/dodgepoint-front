// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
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
  String get localeName => 'ja';

  static String m0(players, size) => "プレイヤー: ${players} · 定員: ${size}";

  static String m1(name) => "勝者: ${name}";

  static String m2(error) => "エラー: ${error}";

  static String m3(count) => "プレイヤー: ${count}";

  static String m4(minutes, seconds) => "${minutes}分${seconds}秒";

  static String m5(count) => "参加者: ${count}";

  static String m6(experience) => "経験値: ${experience}";

  static String m7(id) => "ID: ${id}";

  static String m8(level) => "レベル: ${level}";

  static String m9(nickname) => "ニックネーム: ${nickname}";

  static String m10(rating) => "レーティング: ${rating}";

  static String m11(seconds) => "（${seconds}秒）";

  static String m12(eliminations) => "ベストバトル: ${eliminations}キル";

  static String m13(button) => "何列か埋めると「${button}」ボタンが出る";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountDelete": MessageLookupByLibrary.simpleMessage("アカウントを削除"),
    "accountDeleteCancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "accountDeleteConfirm": MessageLookupByLibrary.simpleMessage("削除"),
    "accountDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "この端末のログイン情報とメールアドレスが削除されます。ゲームのプロフィール（ニックネーム、レーティング、バトル履歴）は残りますが、あなたとの紐付けはなくなります。この操作は取り消せません。",
    ),
    "accountDeleteTitle": MessageLookupByLibrary.simpleMessage("アカウントを削除しますか？"),
    "accountDeleted": MessageLookupByLibrary.simpleMessage("アカウントを削除しました"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Dodgepoint"),
    "arenaGrow": MessageLookupByLibrary.simpleMessage("成長"),
    "arenaGrowInfo": MessageLookupByLibrary.simpleMessage("しばらく体が大きくなります"),
    "arenaPowerInfo": MessageLookupByLibrary.simpleMessage(
      "しばらく手と剣の強さが2倍になります",
    ),
    "arenaShieldInfo": MessageLookupByLibrary.simpleMessage("しばらくダメージを受けません"),
    "arenaSpin": MessageLookupByLibrary.simpleMessage("回転"),
    "arenaSpinInfo": MessageLookupByLibrary.simpleMessage("しばらく手と剣が速く回ります"),
    "avatarGravatar": MessageLookupByLibrary.simpleMessage("Gravatar"),
    "avatarLabel": MessageLookupByLibrary.simpleMessage("アバター"),
    "avatarNone": MessageLookupByLibrary.simpleMessage("なし"),
    "backToMenu": MessageLookupByLibrary.simpleMessage("メニューに戻る"),
    "baseDestroyed": MessageLookupByLibrary.simpleMessage("あなたの基地が破壊されました"),
    "battleCancelled": MessageLookupByLibrary.simpleMessage("バトルがキャンセルされました"),
    "battleJoin": MessageLookupByLibrary.simpleMessage("参加"),
    "battleJoinFailed": MessageLookupByLibrary.simpleMessage("バトルが終了したか満員です"),
    "battleListEmpty": MessageLookupByLibrary.simpleMessage("現在バトルはありません"),
    "battleListPrivateTitle": MessageLookupByLibrary.simpleMessage("プライベートバトル"),
    "battleListSeats": m0,
    "battleListTitle": MessageLookupByLibrary.simpleMessage("バトル"),
    "battleReadyWait": MessageLookupByLibrary.simpleMessage(
      "バトルの準備ができました。少々お待ちください。",
    ),
    "battleTitle": MessageLookupByLibrary.simpleMessage("バトル: Dodgepoint"),
    "battleUnavailable": MessageLookupByLibrary.simpleMessage(
      "サーバーが応答しません。もう一度お試しください",
    ),
    "battleWatch": MessageLookupByLibrary.simpleMessage("観戦"),
    "battleWinner": m1,
    "bonusBlast": MessageLookupByLibrary.simpleMessage("爆発"),
    "bonusBlastInfo": MessageLookupByLibrary.simpleMessage("武器の攻撃が強くなります"),
    "bonusFireRate": MessageLookupByLibrary.simpleMessage("攻撃速度"),
    "bonusFireRateInfo": MessageLookupByLibrary.simpleMessage("武器の攻撃が速くなります"),
    "bonusHeart": MessageLookupByLibrary.simpleMessage("ハート"),
    "bonusHeartInfo": MessageLookupByLibrary.simpleMessage("ライフ+1"),
    "bonusMagnet": MessageLookupByLibrary.simpleMessage("マグネット"),
    "bonusMagnetInfo": MessageLookupByLibrary.simpleMessage("しばらくボーナスを引き寄せます"),
    "bonusMultishot": MessageLookupByLibrary.simpleMessage("マルチアタック"),
    "bonusMultishotInfo": MessageLookupByLibrary.simpleMessage(
      "1回の攻撃のヒット数が増えます",
    ),
    "bonusShield": MessageLookupByLibrary.simpleMessage("シールド"),
    "bonusShieldInfo": MessageLookupByLibrary.simpleMessage("攻撃を防ぎます"),
    "bonusSpeed": MessageLookupByLibrary.simpleMessage("スピード"),
    "bonusSpeedInfo": MessageLookupByLibrary.simpleMessage("しばらく速く走れます"),
    "bonusUnknown": MessageLookupByLibrary.simpleMessage("ボーナス"),
    "bonusUnknownInfo": MessageLookupByLibrary.simpleMessage("不明なボーナス"),
    "bonusWeaponBoost": MessageLookupByLibrary.simpleMessage("強化"),
    "bonusWeaponBoostInfo": MessageLookupByLibrary.simpleMessage("武器の威力+1"),
    "cancelled": MessageLookupByLibrary.simpleMessage("キャンセル済み"),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "connectionLost": MessageLookupByLibrary.simpleMessage("サーバーとの接続が切れました"),
    "crashReports": MessageLookupByLibrary.simpleMessage("クラッシュレポートを送信"),
    "detailsPlayer": MessageLookupByLibrary.simpleMessage("プレイヤー"),
    "detailsTitle": MessageLookupByLibrary.simpleMessage("バトル"),
    "draw": MessageLookupByLibrary.simpleMessage("引き分け"),
    "editProfile": MessageLookupByLibrary.simpleMessage("プロフィールを編集"),
    "effects": MessageLookupByLibrary.simpleMessage("効果音"),
    "emailInvalid": MessageLookupByLibrary.simpleMessage("有効なメールアドレスを入力してください"),
    "emailLabel": MessageLookupByLibrary.simpleMessage("Gravatar用メールアドレス"),
    "error": m2,
    "exitBattleFinished": MessageLookupByLibrary.simpleMessage("最後まで生存"),
    "exitDisconnected": MessageLookupByLibrary.simpleMessage("切断"),
    "exitEliminated": MessageLookupByLibrary.simpleMessage("脱落"),
    "exitIdle": MessageLookupByLibrary.simpleMessage("放置"),
    "exitInBattle": MessageLookupByLibrary.simpleMessage("バトル中"),
    "exitLeft": MessageLookupByLibrary.simpleMessage("退出"),
    "exitNotStarted": MessageLookupByLibrary.simpleMessage("不参加"),
    "gameBackToLobby": MessageLookupByLibrary.simpleMessage("ロビーに戻る"),
    "gameBonusStepOn": MessageLookupByLibrary.simpleMessage("踏むと拾えます"),
    "gameEliminated": MessageLookupByLibrary.simpleMessage("脱落しました"),
    "gameOver": MessageLookupByLibrary.simpleMessage("ゲーム終了"),
    "gamePlayers": m3,
    "gameRating": MessageLookupByLibrary.simpleMessage("ランキング"),
    "gameRestart": MessageLookupByLibrary.simpleMessage("もう一度プレイ"),
    "gameUpgrade": MessageLookupByLibrary.simpleMessage("アップグレード"),
    "gameWeaponStepOn": MessageLookupByLibrary.simpleMessage("踏むと武器が切り替わります"),
    "historyDealt": MessageLookupByLibrary.simpleMessage("与えた数"),
    "historyDuration": m4,
    "historyEliminations": MessageLookupByLibrary.simpleMessage("倒した数"),
    "historyEmpty": MessageLookupByLibrary.simpleMessage("まだバトルがありません"),
    "historyParticipants": m5,
    "historyTaken": MessageLookupByLibrary.simpleMessage("受けた数"),
    "historyTitle": MessageLookupByLibrary.simpleMessage("バトル履歴"),
    "landscapeScreen": MessageLookupByLibrary.simpleMessage("横画面"),
    "linkOpenFailed": MessageLookupByLibrary.simpleMessage("ページを開けませんでした"),
    "loading": MessageLookupByLibrary.simpleMessage("読み込み中..."),
    "localeLoadingError": MessageLookupByLibrary.simpleMessage(
      "言語を読み込めませんでした。後でもう一度お試しください。",
    ),
    "matchFinished": MessageLookupByLibrary.simpleMessage("試合終了"),
    "nextBattleQuestion": MessageLookupByLibrary.simpleMessage("次のバトルを観戦しますか？"),
    "nextBattleWaiting": MessageLookupByLibrary.simpleMessage("次のバトルを待っています…"),
    "nicknameHint": MessageLookupByLibrary.simpleMessage("3～16文字：文字、数字、_、-"),
    "nicknameInvalid": MessageLookupByLibrary.simpleMessage(
      "ニックネームは3～16文字で、文字、数字、_、- が使えます",
    ),
    "nicknameLabel": MessageLookupByLibrary.simpleMessage("ニックネーム"),
    "noInternet": MessageLookupByLibrary.simpleMessage(
      "インターネットに接続されていません。再接続しています",
    ),
    "notYourTurn": MessageLookupByLibrary.simpleMessage("あなたの番ではありません"),
    "play": MessageLookupByLibrary.simpleMessage("プレイ"),
    "playAgain": MessageLookupByLibrary.simpleMessage("もう一度プレイ"),
    "playTraining": MessageLookupByLibrary.simpleMessage("トレーニング"),
    "playWithAi": MessageLookupByLibrary.simpleMessage("AIと対戦"),
    "plusBlade": MessageLookupByLibrary.simpleMessage("+1 剣"),
    "plusPaper": MessageLookupByLibrary.simpleMessage("+1 パー"),
    "plusRock": MessageLookupByLibrary.simpleMessage("+1 グー"),
    "plusScissors": MessageLookupByLibrary.simpleMessage("+1 チョキ"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("プライバシーポリシー"),
    "profile": MessageLookupByLibrary.simpleMessage("プロフィール"),
    "profileExperience": m6,
    "profileId": m7,
    "profileIdCopied": MessageLookupByLibrary.simpleMessage("IDをコピーしました"),
    "profileIdCopy": MessageLookupByLibrary.simpleMessage("IDをコピー"),
    "profileLevel": m8,
    "profileNickname": m9,
    "profileRating": m10,
    "profileSaved": MessageLookupByLibrary.simpleMessage("プロフィールを保存しました"),
    "ratingEliminations": MessageLookupByLibrary.simpleMessage("キル"),
    "ratingEmpty": MessageLookupByLibrary.simpleMessage("まだデータがありません"),
    "ratingHitsDealt": MessageLookupByLibrary.simpleMessage("ヒット"),
    "ratingHitsTaken": MessageLookupByLibrary.simpleMessage("被弾"),
    "ratingOut": MessageLookupByLibrary.simpleMessage("脱落"),
    "ratingPlayer": MessageLookupByLibrary.simpleMessage("プレイヤー"),
    "reconnecting": MessageLookupByLibrary.simpleMessage("再接続しています…"),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "secondsRemaining": m11,
    "serverRestartSoon": MessageLookupByLibrary.simpleMessage(
      "まもなくサーバーを再起動します",
    ),
    "serverUnavailable": MessageLookupByLibrary.simpleMessage(
      "サーバーに接続できません。再接続しています",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "skinBladeInfo": MessageLookupByLibrary.simpleMessage("グー・チョキ・パーの2倍の強さ"),
    "skinPaper": MessageLookupByLibrary.simpleMessage("パー"),
    "skinPaperInfo": MessageLookupByLibrary.simpleMessage("グーに勝ち、チョキに負ける"),
    "skinRock": MessageLookupByLibrary.simpleMessage("グー"),
    "skinRockInfo": MessageLookupByLibrary.simpleMessage("チョキに勝ち、パーに負ける"),
    "skinScissors": MessageLookupByLibrary.simpleMessage("チョキ"),
    "skinScissorsInfo": MessageLookupByLibrary.simpleMessage("パーに勝ち、グーに負ける"),
    "sound": MessageLookupByLibrary.simpleMessage("サウンド"),
    "statsBattles": MessageLookupByLibrary.simpleMessage("バトル"),
    "statsBest": m12,
    "statsEliminations": MessageLookupByLibrary.simpleMessage("キル"),
    "statsHitsDealt": MessageLookupByLibrary.simpleMessage("与えたヒット"),
    "statsHitsTaken": MessageLookupByLibrary.simpleMessage("受けたヒット"),
    "statsSurvived": MessageLookupByLibrary.simpleMessage("生存"),
    "statsTitle": MessageLookupByLibrary.simpleMessage("統計"),
    "teamDefeat": MessageLookupByLibrary.simpleMessage("ほかのチームの勝利"),
    "teamVictory": MessageLookupByLibrary.simpleMessage("あなたのチームの勝利！"),
    "tutorial": MessageLookupByLibrary.simpleMessage("チュートリアル"),
    "tutorialLoot": MessageLookupByLibrary.simpleMessage(
      "ルートボックスを集めよう。中身はグー、チョキ、パー",
    ),
    "tutorialMove": MessageLookupByLibrary.simpleMessage("左下をドラッグして移動"),
    "tutorialSkip": MessageLookupByLibrary.simpleMessage("チュートリアルをスキップ"),
    "tutorialStronger": MessageLookupByLibrary.simpleMessage("紫の手は自分より強い。逃げよう"),
    "tutorialUpgrade": m13,
    "tutorialVictory": MessageLookupByLibrary.simpleMessage(
      "必要な数の剣を最初に集めた人の勝ち",
    ),
    "tutorialWeaker": MessageLookupByLibrary.simpleMessage("緑の手は自分より弱い。攻めよう"),
    "versus": MessageLookupByLibrary.simpleMessage("vs"),
    "vibration": MessageLookupByLibrary.simpleMessage("バイブ"),
    "watchNext": MessageLookupByLibrary.simpleMessage("次のプレイヤー"),
    "watchPrevious": MessageLookupByLibrary.simpleMessage("前のプレイヤー"),
    "watchUnavailable": MessageLookupByLibrary.simpleMessage("バトルを利用できません"),
    "weaponCross": MessageLookupByLibrary.simpleMessage("クロス"),
    "weaponCrossInfo": MessageLookupByLibrary.simpleMessage("前後と左右に発射"),
    "weaponDouble": MessageLookupByLibrary.simpleMessage("ダブル"),
    "weaponDoubleInfo": MessageLookupByLibrary.simpleMessage("平行に2発"),
    "weaponLaser": MessageLookupByLibrary.simpleMessage("レーザー"),
    "weaponLaserInfo": MessageLookupByLibrary.simpleMessage("直線上の全員に当たるビーム"),
    "weaponRocketSalvo": MessageLookupByLibrary.simpleMessage("ロケット斉射"),
    "weaponRocketSalvoInfo": MessageLookupByLibrary.simpleMessage("追尾ロケット"),
    "weaponSingle": MessageLookupByLibrary.simpleMessage("シングル"),
    "weaponSingleInfo": MessageLookupByLibrary.simpleMessage("標的に向かってまっすぐ1発"),
    "weaponSpiral": MessageLookupByLibrary.simpleMessage("スパイラル"),
    "weaponSpiralInfo": MessageLookupByLibrary.simpleMessage("弾がらせん状に広がる"),
    "weaponSpread": MessageLookupByLibrary.simpleMessage("拡散"),
    "weaponSpreadInfo": MessageLookupByLibrary.simpleMessage("扇状に5発"),
    "weaponSwords": MessageLookupByLibrary.simpleMessage("剣"),
    "weaponSwordsInfo": MessageLookupByLibrary.simpleMessage(
      "剣が自分の周りを回転します。右スティックで減速する方向を決めます",
    ),
    "weaponTriple": MessageLookupByLibrary.simpleMessage("トリプル"),
    "weaponTripleInfo": MessageLookupByLibrary.simpleMessage("狭い扇状に3発"),
    "weaponWave": MessageLookupByLibrary.simpleMessage("ウェーブ"),
    "weaponWaveInfo": MessageLookupByLibrary.simpleMessage("弾が波のように飛ぶ"),
    "winner": MessageLookupByLibrary.simpleMessage("勝者:"),
    "youLost": MessageLookupByLibrary.simpleMessage("敗北！"),
    "youWon": MessageLookupByLibrary.simpleMessage("勝利！"),
    "yourTurn": MessageLookupByLibrary.simpleMessage("あなたの番です"),
  };
}
