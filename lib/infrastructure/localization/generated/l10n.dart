// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Dodgepoint`
  String get appTitle {
    return Intl.message('Dodgepoint', name: 'appTitle', desc: '', args: []);
  }

  /// `Play`
  String get play {
    return Intl.message('Play', name: 'play', desc: '', args: []);
  }

  /// `Training`
  String get playTraining {
    return Intl.message('Training', name: 'playTraining', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Music`
  String get music {
    return Intl.message('Music', name: 'music', desc: '', args: []);
  }

  /// `Static`
  String get musicStatic {
    return Intl.message('Static', name: 'musicStatic', desc: '', args: []);
  }

  /// `Adaptive`
  String get musicAdaptive {
    return Intl.message('Adaptive', name: 'musicAdaptive', desc: '', args: []);
  }

  /// `Silence`
  String get musicSilence {
    return Intl.message('Silence', name: 'musicSilence', desc: '', args: []);
  }

  /// `Effects`
  String get effects {
    return Intl.message('Effects', name: 'effects', desc: '', args: []);
  }

  /// `Vibration`
  String get vibration {
    return Intl.message('Vibration', name: 'vibration', desc: '', args: []);
  }

  /// `Send crash reports`
  String get crashReports {
    return Intl.message(
      'Send crash reports',
      name: 'crashReports',
      desc: '',
      args: [],
    );
  }

  /// `Landscape screen`
  String get landscapeScreen {
    return Intl.message(
      'Landscape screen',
      name: 'landscapeScreen',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `ID: {id}`
  String profileId(Object id) {
    return Intl.message('ID: $id', name: 'profileId', desc: '', args: [id]);
  }

  /// `Nickname: {nickname}`
  String profileNickname(Object nickname) {
    return Intl.message(
      'Nickname: $nickname',
      name: 'profileNickname',
      desc: '',
      args: [nickname],
    );
  }

  /// `Level: {level}`
  String profileLevel(Object level) {
    return Intl.message(
      'Level: $level',
      name: 'profileLevel',
      desc: '',
      args: [level],
    );
  }

  /// `Rating: {rating}`
  String profileRating(Object rating) {
    return Intl.message(
      'Rating: $rating',
      name: 'profileRating',
      desc: '',
      args: [rating],
    );
  }

  /// `Experience: {experience}`
  String profileExperience(Object experience) {
    return Intl.message(
      'Experience: $experience',
      name: 'profileExperience',
      desc: '',
      args: [experience],
    );
  }

  /// `Loading...`
  String get loading {
    return Intl.message('Loading...', name: 'loading', desc: '', args: []);
  }

  /// `Error: {error}`
  String error(Object error) {
    return Intl.message(
      'Error: $error',
      name: 'error',
      desc: '',
      args: [error],
    );
  }

  /// `Connection to the server was lost`
  String get connectionLost {
    return Intl.message(
      'Connection to the server was lost',
      name: 'connectionLost',
      desc: '',
      args: [],
    );
  }

  /// `Server unavailable, trying to connect`
  String get serverUnavailable {
    return Intl.message(
      'Server unavailable, trying to connect',
      name: 'serverUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No internet, trying to connect`
  String get noInternet {
    return Intl.message(
      'No internet, trying to connect',
      name: 'noInternet',
      desc: '',
      args: [],
    );
  }

  /// `Reconnecting…`
  String get reconnecting {
    return Intl.message(
      'Reconnecting…',
      name: 'reconnecting',
      desc: '',
      args: [],
    );
  }

  /// `Battle: Dodgepoint`
  String get battleTitle {
    return Intl.message(
      'Battle: Dodgepoint',
      name: 'battleTitle',
      desc: '',
      args: [],
    );
  }

  /// `Match finished`
  String get matchFinished {
    return Intl.message(
      'Match finished',
      name: 'matchFinished',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get cancelled {
    return Intl.message('Cancelled', name: 'cancelled', desc: '', args: []);
  }

  /// `Draw`
  String get draw {
    return Intl.message('Draw', name: 'draw', desc: '', args: []);
  }

  /// `You won!`
  String get youWon {
    return Intl.message('You won!', name: 'youWon', desc: '', args: []);
  }

  /// `You lost!`
  String get youLost {
    return Intl.message('You lost!', name: 'youLost', desc: '', args: []);
  }

  /// `Play again`
  String get playAgain {
    return Intl.message('Play again', name: 'playAgain', desc: '', args: []);
  }

  /// `Back to menu`
  String get backToMenu {
    return Intl.message('Back to menu', name: 'backToMenu', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Play with AI`
  String get playWithAi {
    return Intl.message('Play with AI', name: 'playWithAi', desc: '', args: []);
  }

  /// `vs`
  String get versus {
    return Intl.message('vs', name: 'versus', desc: '', args: []);
  }

  /// `Winner:`
  String get winner {
    return Intl.message('Winner:', name: 'winner', desc: '', args: []);
  }

  /// `Battle cancelled`
  String get battleCancelled {
    return Intl.message(
      'Battle cancelled',
      name: 'battleCancelled',
      desc: '',
      args: [],
    );
  }

  /// `The server is not responding. Please try again`
  String get battleUnavailable {
    return Intl.message(
      'The server is not responding. Please try again',
      name: 'battleUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Battle ready, wait a sec.`
  String get battleReadyWait {
    return Intl.message(
      'Battle ready, wait a sec.',
      name: 'battleReadyWait',
      desc: '',
      args: [],
    );
  }

  /// `Your turn`
  String get yourTurn {
    return Intl.message('Your turn', name: 'yourTurn', desc: '', args: []);
  }

  /// `Not your turn`
  String get notYourTurn {
    return Intl.message(
      'Not your turn',
      name: 'notYourTurn',
      desc: '',
      args: [],
    );
  }

  /// `({seconds} s)`
  String secondsRemaining(Object seconds) {
    return Intl.message(
      '($seconds s)',
      name: 'secondsRemaining',
      desc: '',
      args: [seconds],
    );
  }

  /// `Failed to load locale. Please try again later.`
  String get localeLoadingError {
    return Intl.message(
      'Failed to load locale. Please try again later.',
      name: 'localeLoadingError',
      desc: '',
      args: [],
    );
  }

  /// `Players: {count}`
  String gamePlayers(Object count) {
    return Intl.message(
      'Players: $count',
      name: 'gamePlayers',
      desc: '',
      args: [count],
    );
  }

  /// `Game over`
  String get gameOver {
    return Intl.message('Game over', name: 'gameOver', desc: '', args: []);
  }

  /// `You are out`
  String get gameEliminated {
    return Intl.message(
      'You are out',
      name: 'gameEliminated',
      desc: '',
      args: [],
    );
  }

  /// `Play again`
  String get gameRestart {
    return Intl.message('Play again', name: 'gameRestart', desc: '', args: []);
  }

  /// `Back to lobby`
  String get gameBackToLobby {
    return Intl.message(
      'Back to lobby',
      name: 'gameBackToLobby',
      desc: '',
      args: [],
    );
  }

  /// `Edit profile`
  String get editProfile {
    return Intl.message(
      'Edit profile',
      name: 'editProfile',
      desc: '',
      args: [],
    );
  }

  /// `Nickname`
  String get nicknameLabel {
    return Intl.message('Nickname', name: 'nicknameLabel', desc: '', args: []);
  }

  /// `3–16 characters: letters, digits, _ and -`
  String get nicknameHint {
    return Intl.message(
      '3–16 characters: letters, digits, _ and -',
      name: 'nicknameHint',
      desc: '',
      args: [],
    );
  }

  /// `Nickname must be 3–16 characters: letters, digits, _ and -`
  String get nicknameInvalid {
    return Intl.message(
      'Nickname must be 3–16 characters: letters, digits, _ and -',
      name: 'nicknameInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Avatar`
  String get avatarLabel {
    return Intl.message('Avatar', name: 'avatarLabel', desc: '', args: []);
  }

  /// `None`
  String get avatarNone {
    return Intl.message('None', name: 'avatarNone', desc: '', args: []);
  }

  /// `Gravatar`
  String get avatarGravatar {
    return Intl.message('Gravatar', name: 'avatarGravatar', desc: '', args: []);
  }

  /// `Email for Gravatar`
  String get emailLabel {
    return Intl.message(
      'Email for Gravatar',
      name: 'emailLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid email`
  String get emailInvalid {
    return Intl.message(
      'Enter a valid email',
      name: 'emailInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Profile saved`
  String get profileSaved {
    return Intl.message(
      'Profile saved',
      name: 'profileSaved',
      desc: '',
      args: [],
    );
  }

  /// `Rating`
  String get gameRating {
    return Intl.message('Rating', name: 'gameRating', desc: '', args: []);
  }

  /// `Player`
  String get ratingPlayer {
    return Intl.message('Player', name: 'ratingPlayer', desc: '', args: []);
  }

  /// `Hits`
  String get ratingHitsDealt {
    return Intl.message('Hits', name: 'ratingHitsDealt', desc: '', args: []);
  }

  /// `Taken`
  String get ratingHitsTaken {
    return Intl.message('Taken', name: 'ratingHitsTaken', desc: '', args: []);
  }

  /// `Kills`
  String get ratingEliminations {
    return Intl.message(
      'Kills',
      name: 'ratingEliminations',
      desc: '',
      args: [],
    );
  }

  /// `No data yet`
  String get ratingEmpty {
    return Intl.message('No data yet', name: 'ratingEmpty', desc: '', args: []);
  }

  /// `out`
  String get ratingOut {
    return Intl.message('out', name: 'ratingOut', desc: '', args: []);
  }

  /// `Single`
  String get weaponSingle {
    return Intl.message('Single', name: 'weaponSingle', desc: '', args: []);
  }

  /// `Laser`
  String get weaponLaser {
    return Intl.message('Laser', name: 'weaponLaser', desc: '', args: []);
  }

  /// `Spiral`
  String get weaponSpiral {
    return Intl.message('Spiral', name: 'weaponSpiral', desc: '', args: []);
  }

  /// `Wave`
  String get weaponWave {
    return Intl.message('Wave', name: 'weaponWave', desc: '', args: []);
  }

  /// `One shot straight at the target`
  String get weaponSingleInfo {
    return Intl.message(
      'One shot straight at the target',
      name: 'weaponSingleInfo',
      desc: '',
      args: [],
    );
  }

  /// `A beam that hits everyone in line`
  String get weaponLaserInfo {
    return Intl.message(
      'A beam that hits everyone in line',
      name: 'weaponLaserInfo',
      desc: '',
      args: [],
    );
  }

  /// `The shot flies in a spiral`
  String get weaponSpiralInfo {
    return Intl.message(
      'The shot flies in a spiral',
      name: 'weaponSpiralInfo',
      desc: '',
      args: [],
    );
  }

  /// `The shot flies in a wave`
  String get weaponWaveInfo {
    return Intl.message(
      'The shot flies in a wave',
      name: 'weaponWaveInfo',
      desc: '',
      args: [],
    );
  }

  /// `Step on it to switch weapons`
  String get gameWeaponStepOn {
    return Intl.message(
      'Step on it to switch weapons',
      name: 'gameWeaponStepOn',
      desc: '',
      args: [],
    );
  }

  /// `Swords`
  String get weaponSwords {
    return Intl.message('Swords', name: 'weaponSwords', desc: '', args: []);
  }

  /// `Swords spin around you; the right stick sets where they slow down`
  String get weaponSwordsInfo {
    return Intl.message(
      'Swords spin around you; the right stick sets where they slow down',
      name: 'weaponSwordsInfo',
      desc: '',
      args: [],
    );
  }

  /// `Battle history`
  String get historyTitle {
    return Intl.message(
      'Battle history',
      name: 'historyTitle',
      desc: '',
      args: [],
    );
  }

  /// `No battles yet`
  String get historyEmpty {
    return Intl.message(
      'No battles yet',
      name: 'historyEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Participants: {count}`
  String historyParticipants(Object count) {
    return Intl.message(
      'Participants: $count',
      name: 'historyParticipants',
      desc: '',
      args: [count],
    );
  }

  /// `{minutes} min {seconds} s`
  String historyDuration(Object minutes, Object seconds) {
    return Intl.message(
      '$minutes min $seconds s',
      name: 'historyDuration',
      desc: '',
      args: [minutes, seconds],
    );
  }

  /// `Dealt`
  String get historyDealt {
    return Intl.message('Dealt', name: 'historyDealt', desc: '', args: []);
  }

  /// `Taken`
  String get historyTaken {
    return Intl.message('Taken', name: 'historyTaken', desc: '', args: []);
  }

  /// `Eliminated`
  String get historyEliminations {
    return Intl.message(
      'Eliminated',
      name: 'historyEliminations',
      desc: '',
      args: [],
    );
  }

  /// `In battle`
  String get exitInBattle {
    return Intl.message('In battle', name: 'exitInBattle', desc: '', args: []);
  }

  /// `Eliminated`
  String get exitEliminated {
    return Intl.message(
      'Eliminated',
      name: 'exitEliminated',
      desc: '',
      args: [],
    );
  }

  /// `Left`
  String get exitLeft {
    return Intl.message('Left', name: 'exitLeft', desc: '', args: []);
  }

  /// `Disconnected`
  String get exitDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'exitDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Idle`
  String get exitIdle {
    return Intl.message('Idle', name: 'exitIdle', desc: '', args: []);
  }

  /// `Did not join`
  String get exitNotStarted {
    return Intl.message(
      'Did not join',
      name: 'exitNotStarted',
      desc: '',
      args: [],
    );
  }

  /// `Survived to the end`
  String get exitBattleFinished {
    return Intl.message(
      'Survived to the end',
      name: 'exitBattleFinished',
      desc: '',
      args: [],
    );
  }

  /// `Battle`
  String get detailsTitle {
    return Intl.message('Battle', name: 'detailsTitle', desc: '', args: []);
  }

  /// `Player`
  String get detailsPlayer {
    return Intl.message('Player', name: 'detailsPlayer', desc: '', args: []);
  }

  /// `Statistics`
  String get statsTitle {
    return Intl.message('Statistics', name: 'statsTitle', desc: '', args: []);
  }

  /// `Battles`
  String get statsBattles {
    return Intl.message('Battles', name: 'statsBattles', desc: '', args: []);
  }

  /// `Survived`
  String get statsSurvived {
    return Intl.message('Survived', name: 'statsSurvived', desc: '', args: []);
  }

  /// `Eliminations`
  String get statsEliminations {
    return Intl.message(
      'Eliminations',
      name: 'statsEliminations',
      desc: '',
      args: [],
    );
  }

  /// `Hits dealt`
  String get statsHitsDealt {
    return Intl.message(
      'Hits dealt',
      name: 'statsHitsDealt',
      desc: '',
      args: [],
    );
  }

  /// `Hits taken`
  String get statsHitsTaken {
    return Intl.message(
      'Hits taken',
      name: 'statsHitsTaken',
      desc: '',
      args: [],
    );
  }

  /// `Best battle: {eliminations} eliminations`
  String statsBest(Object eliminations) {
    return Intl.message(
      'Best battle: $eliminations eliminations',
      name: 'statsBest',
      desc: '',
      args: [eliminations],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Heart`
  String get bonusHeart {
    return Intl.message('Heart', name: 'bonusHeart', desc: '', args: []);
  }

  /// `Lives: +{count}`
  String bonusHeartInfo(Object count) {
    return Intl.message(
      'Lives: +$count',
      name: 'bonusHeartInfo',
      desc: '',
      args: [count],
    );
  }

  /// `Speed`
  String get bonusSpeed {
    return Intl.message('Speed', name: 'bonusSpeed', desc: '', args: []);
  }

  /// `Run faster for a while`
  String get bonusSpeedInfo {
    return Intl.message(
      'Run faster for a while',
      name: 'bonusSpeedInfo',
      desc: '',
      args: [],
    );
  }

  /// `Attack speed`
  String get bonusFireRate {
    return Intl.message(
      'Attack speed',
      name: 'bonusFireRate',
      desc: '',
      args: [],
    );
  }

  /// `Your weapon hits more often`
  String get bonusFireRateInfo {
    return Intl.message(
      'Your weapon hits more often',
      name: 'bonusFireRateInfo',
      desc: '',
      args: [],
    );
  }

  /// `Shield`
  String get bonusShield {
    return Intl.message('Shield', name: 'bonusShield', desc: '', args: []);
  }

  /// `Wider armor for a while`
  String get bonusShieldInfo {
    return Intl.message(
      'Wider armor for a while',
      name: 'bonusShieldInfo',
      desc: '',
      args: [],
    );
  }

  /// `Saves you from one strike`
  String get bonusShieldStrikeInfo {
    return Intl.message(
      'Saves you from one strike',
      name: 'bonusShieldStrikeInfo',
      desc: '',
      args: [],
    );
  }

  /// `Multi-attack`
  String get bonusMultishot {
    return Intl.message(
      'Multi-attack',
      name: 'bonusMultishot',
      desc: '',
      args: [],
    );
  }

  /// `+1 shot per volley for 10 s`
  String get bonusMultishotInfo {
    return Intl.message(
      '+1 shot per volley for 10 s',
      name: 'bonusMultishotInfo',
      desc: '',
      args: [],
    );
  }

  /// `Blast`
  String get bonusBlast {
    return Intl.message('Blast', name: 'bonusBlast', desc: '', args: []);
  }

  /// `Shots are twice as big for 10 s`
  String get bonusBlastInfo {
    return Intl.message(
      'Shots are twice as big for 10 s',
      name: 'bonusBlastInfo',
      desc: '',
      args: [],
    );
  }

  /// `Magnet`
  String get bonusMagnet {
    return Intl.message('Magnet', name: 'bonusMagnet', desc: '', args: []);
  }

  /// `Pulls bonuses to you for a while`
  String get bonusMagnetInfo {
    return Intl.message(
      'Pulls bonuses to you for a while',
      name: 'bonusMagnetInfo',
      desc: '',
      args: [],
    );
  }

  /// `Spin`
  String get arenaSpin {
    return Intl.message('Spin', name: 'arenaSpin', desc: '', args: []);
  }

  /// `Your hands and swords spin faster for a while`
  String get arenaSpinInfo {
    return Intl.message(
      'Your hands and swords spin faster for a while',
      name: 'arenaSpinInfo',
      desc: '',
      args: [],
    );
  }

  /// `Growth`
  String get arenaGrow {
    return Intl.message('Growth', name: 'arenaGrow', desc: '', args: []);
  }

  /// `You grow bigger for a while`
  String get arenaGrowInfo {
    return Intl.message(
      'You grow bigger for a while',
      name: 'arenaGrowInfo',
      desc: '',
      args: [],
    );
  }

  /// `Hands and swords are twice as strong for a while`
  String get arenaPowerInfo {
    return Intl.message(
      'Hands and swords are twice as strong for a while',
      name: 'arenaPowerInfo',
      desc: '',
      args: [],
    );
  }

  /// `You take no damage for a while`
  String get arenaShieldInfo {
    return Intl.message(
      'You take no damage for a while',
      name: 'arenaShieldInfo',
      desc: '',
      args: [],
    );
  }

  /// `Boost`
  String get bonusWeaponBoost {
    return Intl.message('Boost', name: 'bonusWeaponBoost', desc: '', args: []);
  }

  /// `Wide view`
  String get bonusView {
    return Intl.message('Wide view', name: 'bonusView', desc: '', args: []);
  }

  /// `See wider for a while`
  String get bonusViewInfo {
    return Intl.message(
      'See wider for a while',
      name: 'bonusViewInfo',
      desc: '',
      args: [],
    );
  }

  /// `Invisibility`
  String get bonusInvisibility {
    return Intl.message(
      'Invisibility',
      name: 'bonusInvisibility',
      desc: '',
      args: [],
    );
  }

  /// `Nobody sees you until you strike`
  String get bonusInvisibilityInfo {
    return Intl.message(
      'Nobody sees you until you strike',
      name: 'bonusInvisibilityInfo',
      desc: '',
      args: [],
    );
  }

  /// `Dash`
  String get bonusDash {
    return Intl.message('Dash', name: 'bonusDash', desc: '', args: []);
  }

  /// `Run faster, even backwards`
  String get bonusDashInfo {
    return Intl.message(
      'Run faster, even backwards',
      name: 'bonusDashInfo',
      desc: '',
      args: [],
    );
  }

  /// `Sense`
  String get bonusSense {
    return Intl.message('Sense', name: 'bonusSense', desc: '', args: []);
  }

  /// `See everyone nearby, even behind you`
  String get bonusSenseInfo {
    return Intl.message(
      'See everyone nearby, even behind you',
      name: 'bonusSenseInfo',
      desc: '',
      args: [],
    );
  }

  /// `Trap`
  String get bonusTrap {
    return Intl.message('Trap', name: 'bonusTrap', desc: '', args: []);
  }

  /// `Whoever steps on it stands still for 2 seconds`
  String get bonusTrapInfo {
    return Intl.message(
      'Whoever steps on it stands still for 2 seconds',
      name: 'bonusTrapInfo',
      desc: '',
      args: [],
    );
  }

  /// `Haste`
  String get bonusHaste {
    return Intl.message('Haste', name: 'bonusHaste', desc: '', args: []);
  }

  /// `Strike 10% faster until you fall`
  String get bonusHasteInfo {
    return Intl.message(
      'Strike 10% faster until you fall',
      name: 'bonusHasteInfo',
      desc: '',
      args: [],
    );
  }

  /// `+{count} damage per shot, permanent`
  String bonusWeaponBoostInfo(Object count) {
    return Intl.message(
      '+$count damage per shot, permanent',
      name: 'bonusWeaponBoostInfo',
      desc: '',
      args: [count],
    );
  }

  /// `Bonus`
  String get bonusUnknown {
    return Intl.message('Bonus', name: 'bonusUnknown', desc: '', args: []);
  }

  /// `Unknown bonus`
  String get bonusUnknownInfo {
    return Intl.message(
      'Unknown bonus',
      name: 'bonusUnknownInfo',
      desc: '',
      args: [],
    );
  }

  /// `Step on it to pick up`
  String get gameBonusStepOn {
    return Intl.message(
      'Step on it to pick up',
      name: 'gameBonusStepOn',
      desc: '',
      args: [],
    );
  }

  /// `Copy ID`
  String get profileIdCopy {
    return Intl.message('Copy ID', name: 'profileIdCopy', desc: '', args: []);
  }

  /// `ID copied`
  String get profileIdCopied {
    return Intl.message(
      'ID copied',
      name: 'profileIdCopied',
      desc: '',
      args: [],
    );
  }

  /// `Delete account`
  String get accountDelete {
    return Intl.message(
      'Delete account',
      name: 'accountDelete',
      desc: '',
      args: [],
    );
  }

  /// `Delete account?`
  String get accountDeleteTitle {
    return Intl.message(
      'Delete account?',
      name: 'accountDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your sign-in on this device and your email will be deleted. The game profile (nickname, rating, battle history) stays but will no longer be linked to you. This cannot be undone.`
  String get accountDeleteMessage {
    return Intl.message(
      'Your sign-in on this device and your email will be deleted. The game profile (nickname, rating, battle history) stays but will no longer be linked to you. This cannot be undone.',
      name: 'accountDeleteMessage',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get accountDeleteConfirm {
    return Intl.message(
      'Delete',
      name: 'accountDeleteConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get accountDeleteCancel {
    return Intl.message(
      'Cancel',
      name: 'accountDeleteCancel',
      desc: '',
      args: [],
    );
  }

  /// `Account deleted`
  String get accountDeleted {
    return Intl.message(
      'Account deleted',
      name: 'accountDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Privacy policy`
  String get privacyPolicy {
    return Intl.message(
      'Privacy policy',
      name: 'privacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the page`
  String get linkOpenFailed {
    return Intl.message(
      'Could not open the page',
      name: 'linkOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Battles`
  String get battleListTitle {
    return Intl.message('Battles', name: 'battleListTitle', desc: '', args: []);
  }

  /// `Private battles`
  String get battleListPrivateTitle {
    return Intl.message(
      'Private battles',
      name: 'battleListPrivateTitle',
      desc: '',
      args: [],
    );
  }

  /// `No battles right now`
  String get battleListEmpty {
    return Intl.message(
      'No battles right now',
      name: 'battleListEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Watch`
  String get battleWatch {
    return Intl.message('Watch', name: 'battleWatch', desc: '', args: []);
  }

  /// `Join`
  String get battleJoin {
    return Intl.message('Join', name: 'battleJoin', desc: '', args: []);
  }

  /// `Players: {players} · seats: {size}`
  String battleListSeats(Object players, Object size) {
    return Intl.message(
      'Players: $players · seats: $size',
      name: 'battleListSeats',
      desc: '',
      args: [players, size],
    );
  }

  /// `The battle is over or full`
  String get battleJoinFailed {
    return Intl.message(
      'The battle is over or full',
      name: 'battleJoinFailed',
      desc: '',
      args: [],
    );
  }

  /// `The battle is unavailable`
  String get watchUnavailable {
    return Intl.message(
      'The battle is unavailable',
      name: 'watchUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Watch the next battle?`
  String get nextBattleQuestion {
    return Intl.message(
      'Watch the next battle?',
      name: 'nextBattleQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for the next battle…`
  String get nextBattleWaiting {
    return Intl.message(
      'Waiting for the next battle…',
      name: 'nextBattleWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Previous player`
  String get watchPrevious {
    return Intl.message(
      'Previous player',
      name: 'watchPrevious',
      desc: '',
      args: [],
    );
  }

  /// `Next player`
  String get watchNext {
    return Intl.message('Next player', name: 'watchNext', desc: '', args: []);
  }

  /// `Auto camera: the leader and random players`
  String get watchAuto {
    return Intl.message(
      'Auto camera: the leader and random players',
      name: 'watchAuto',
      desc: '',
      args: [],
    );
  }

  /// `See through the player's eyes`
  String get watchShadows {
    return Intl.message(
      'See through the player\'s eyes',
      name: 'watchShadows',
      desc: '',
      args: [],
    );
  }

  /// `The server will restart soon`
  String get serverRestartSoon {
    return Intl.message(
      'The server will restart soon',
      name: 'serverRestartSoon',
      desc: 'TASK-156: a service is being deployed',
      args: [],
    );
  }

  /// `Rock`
  String get skinRock {
    return Intl.message('Rock', name: 'skinRock', desc: '', args: []);
  }

  /// `Scissors`
  String get skinScissors {
    return Intl.message('Scissors', name: 'skinScissors', desc: '', args: []);
  }

  /// `Paper`
  String get skinPaper {
    return Intl.message('Paper', name: 'skinPaper', desc: '', args: []);
  }

  /// `Beats scissors, loses to paper`
  String get skinRockInfo {
    return Intl.message(
      'Beats scissors, loses to paper',
      name: 'skinRockInfo',
      desc: '',
      args: [],
    );
  }

  /// `Beats paper, loses to rock`
  String get skinScissorsInfo {
    return Intl.message(
      'Beats paper, loses to rock',
      name: 'skinScissorsInfo',
      desc: '',
      args: [],
    );
  }

  /// `Beats rock, loses to scissors`
  String get skinPaperInfo {
    return Intl.message(
      'Beats rock, loses to scissors',
      name: 'skinPaperInfo',
      desc: '',
      args: [],
    );
  }

  /// `+1 rock`
  String get plusRock {
    return Intl.message('+1 rock', name: 'plusRock', desc: '', args: []);
  }

  /// `+1 scissors`
  String get plusScissors {
    return Intl.message(
      '+1 scissors',
      name: 'plusScissors',
      desc: '',
      args: [],
    );
  }

  /// `+1 paper`
  String get plusPaper {
    return Intl.message('+1 paper', name: 'plusPaper', desc: '', args: []);
  }

  /// `Twice as strong as rock, paper and scissors`
  String get skinBladeInfo {
    return Intl.message(
      'Twice as strong as rock, paper and scissors',
      name: 'skinBladeInfo',
      desc: '',
      args: [],
    );
  }

  /// `+1 sword`
  String get plusBlade {
    return Intl.message('+1 sword', name: 'plusBlade', desc: '', args: []);
  }

  /// `Upgrade`
  String get gameUpgrade {
    return Intl.message('Upgrade', name: 'gameUpgrade', desc: '', args: []);
  }

  /// `Winner: {name}`
  String battleWinner(Object name) {
    return Intl.message(
      'Winner: $name',
      name: 'battleWinner',
      desc: '',
      args: [name],
    );
  }

  /// `Tutorial`
  String get tutorial {
    return Intl.message('Tutorial', name: 'tutorial', desc: '', args: []);
  }

  /// `Skip tutorial`
  String get tutorialSkip {
    return Intl.message(
      'Skip tutorial',
      name: 'tutorialSkip',
      desc: '',
      args: [],
    );
  }

  /// `Drag at the bottom left to move`
  String get tutorialMove {
    return Intl.message(
      'Drag at the bottom left to move',
      name: 'tutorialMove',
      desc: '',
      args: [],
    );
  }

  /// `Collect loot boxes: they hold rocks, scissors and paper`
  String get tutorialLoot {
    return Intl.message(
      'Collect loot boxes: they hold rocks, scissors and paper',
      name: 'tutorialLoot',
      desc: '',
      args: [],
    );
  }

  /// `Green hands are weaker than yours: hit them`
  String get tutorialWeaker {
    return Intl.message(
      'Green hands are weaker than yours: hit them',
      name: 'tutorialWeaker',
      desc: '',
      args: [],
    );
  }

  /// `Purple hands are stronger: run away`
  String get tutorialStronger {
    return Intl.message(
      'Purple hands are stronger: run away',
      name: 'tutorialStronger',
      desc: '',
      args: [],
    );
  }

  /// `Fill several rows and the “{button}” button appears`
  String tutorialUpgrade(Object button) {
    return Intl.message(
      'Fill several rows and the “$button” button appears',
      name: 'tutorialUpgrade',
      desc: '',
      args: [button],
    );
  }

  /// `The first to collect enough swords wins`
  String get tutorialVictory {
    return Intl.message(
      'The first to collect enough swords wins',
      name: 'tutorialVictory',
      desc: '',
      args: [],
    );
  }

  /// `Your team won!`
  String get teamVictory {
    return Intl.message(
      'Your team won!',
      name: 'teamVictory',
      desc: '',
      args: [],
    );
  }

  /// `Another team won`
  String get teamDefeat {
    return Intl.message(
      'Another team won',
      name: 'teamDefeat',
      desc: '',
      args: [],
    );
  }

  /// `Your base was destroyed`
  String get baseDestroyed {
    return Intl.message(
      'Your base was destroyed',
      name: 'baseDestroyed',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'de'),
      Locale.fromSubtags(languageCode: 'es'),
      Locale.fromSubtags(languageCode: 'fr'),
      Locale.fromSubtags(languageCode: 'hi'),
      Locale.fromSubtags(languageCode: 'id'),
      Locale.fromSubtags(languageCode: 'it'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'pl'),
      Locale.fromSubtags(languageCode: 'pt'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'th'),
      Locale.fromSubtags(languageCode: 'tr'),
      Locale.fromSubtags(languageCode: 'uk'),
      Locale.fromSubtags(languageCode: 'vi'),
      Locale.fromSubtags(languageCode: 'zh'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
