import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/api/battle_client_provider.dart';
import 'package:front/features/game/infrastructure/battle_channel.dart';
import 'package:front/features/game/infrastructure/battle_channel_provider.dart';
import 'package:front/features/game/presentation/battle_join_flow.dart';
import 'package:front/features/game/presentation/battle_reconnect.dart';
import 'package:front/features/game/presentation/battle_snapshot_gate.dart';
import 'package:front/features/game/presentation/battle_leave.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/flame/game_palette.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/infrastructure/telemetry/client_telemetry_probes.dart';
import 'package:front/features/game/presentation/intent_sender.dart';
import 'package:front/features/game/presentation/keyboard_bindings.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/sword_breaks.dart';
import 'package:front/features/game/presentation/battle_rating_poller.dart';
import 'package:front/features/game/ui/widgets/maintenance_banner.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/features/game/ui/widgets/teams_board.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/ui/widgets/arena_canvas.dart';
import 'package:front/features/game/ui/widgets/primary_weapon_badge.dart';
import 'package:front/features/game/ui/widgets/effects_bar.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/game_over_panel.dart';
import 'package:front/features/game/ui/widgets/melee_badge.dart';
import 'package:front/features/game/ui/widgets/reconnect_overlay.dart';
import 'package:front/features/game/ui/widgets/respawn_countdown.dart';
import 'package:front/features/game/ui/widgets/upgrade_button.dart';
import 'package:front/features/game/ui/widgets/weapon_pick_prompt.dart';
import 'package:front/features/game/ui/widgets/winner_panel.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/features/game/ui/widgets/waiting_panel.dart';
import 'package:front/app_game.dart';
import 'package:front/features/onboarding/newcomer.dart';
import 'package:front/features/onboarding/tutorial.dart';
import 'package:front/features/onboarding/tutorial_panel.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/profile/providers/profile_provider.dart';
import 'package:front/infrastructure/audio/battle_music.dart';
import 'package:front/infrastructure/audio/battle_music_provider.dart';
import 'package:front/infrastructure/audio/sword_break_sound.dart';
import 'package:front/infrastructure/feedback/event_feedback_service_provider.dart';
import 'package:front/infrastructure/feedback/events/lose_event.dart';
import 'package:front/infrastructure/feedback/events/reject_move_event.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/server_status/server_banner.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// Экран сетевой битвы. Входит в бой по HTTP (initBattle, свойства битвы), подключается
/// к сформированной битве по streaming, отображает снимки арены и отправляет намерения.
/// Мир считается на сервере.
class GameScreen extends ConsumerWidget {
  /// Тренировка (TASK-2): личная арена с ботами, которые не стреляют.
  final bool training;

  /// Войти именно в этот бой (TASK-100, «Присоединиться»); null — подбор.
  final String? battleId;

  const GameScreen({super.key, this.training = false, this.battleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channel = ref.watch(battleChannelProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: channel.when(
        data: (channel) => _BattleArena(
          channel: channel,
          training: training,
          battleId: battleId,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => GameOverPanel(
          title: ServerBanner.text(S.of(context), ref.watch(serverStatusProvider)) ?? S.of(context).battleUnavailable,
          onRestart: () {
            if (ref.read(myProfileProvider).hasError) ref.invalidate(myProfileProvider);
            ref.invalidate(battleChannelProvider);
          },
          onExit: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

class _BattleArena extends ConsumerStatefulWidget {
  final BattleChannel channel;
  final bool training;
  final String? battleId;

  const _BattleArena({
    required this.channel,
    this.training = false,
    this.battleId,
  });

  @override
  ConsumerState<_BattleArena> createState() => _BattleArenaState();
}

class _BattleArenaState extends ConsumerState<_BattleArena> with WidgetsBindingObserver {
  late final BattleView _view;
  final ParticipantProfiles _profiles = ParticipantProfiles();
  late final GameControls _controls;
  late final IntentSender _sender;
  late final ClientTelemetryProbes _probes;
  late final DodgeGame _game;
  late final BattleMusic _music;
  final FocusNode _focusNode = FocusNode();
  StreamSubscription<BattleState>? _subscription;
  StreamSubscription<BattleStartResult>? _startSubscription;
  late final BattleClient _client;
  late final BattleJoinFlow _join;
  late final BattleRatingPoller _rating;
  late final BattleReconnect _reconnect = BattleReconnect(
    connect: _channel.reconnect,
    resume: _resume,
    awaitsSnapshot: () => (_view.value?.isStarted ?? false) && (_view.me?.isActive ?? false),
    onFailed: _onReconnectFailed,
  );

  /// Таблица рейтинга поверх арены открыта.
  bool _showRating = false;

  /// Какие снимки показывать: «Заново» может вернуть в ту же битву (TASK-34).
  late final BattleSnapshotGate _gate;

  double? _lastLives;

  /// Когда выбыл в ближнем бою (TASK-262); null — в строю.
  DateTime? _downAt;

  /// Сколько раз игрок появлялся у базы (TASK-209).
  int _lastRespawns = 0;

  /// Обучение (TASK-224) — только в тренировке Spin Sword Arena.
  late final Tutorial? _tutorial = widget.training && appGame == AppGame.spinSword ? Tutorial() : null;

  /// Первый заход в тренировку: стрелка на кнопку обучения, пока её не нажали.
  bool _pointTutorial = false;

  /// Свои сломанные мечи — для звука (TASK-181).
  final _swordBreaks = SwordBreaks();

  BattleChannel get _channel => widget.channel;

  @override
  void initState() {
    super.initState();
    final telemetry = _channel.telemetry;
    _view = BattleView(
      _channel.profileId,
      telemetry: BattleViewTelemetry(
        correction: telemetry.correction,
        extrapolation: telemetry.extrapolation,
        clockLateness: telemetry.clockLateness,
        clockReset: telemetry.clockReset,
      ),
    );
    _probes = ClientTelemetryProbes(telemetry)..start();
    _controls = GameControls();
    _sender = IntentSender(
      controls: _controls,
      canSend: () => _view.value?.isStarted == true && _view.me?.isActive == true,
      send: (intent) {
        final battle = _view.value;
        return battle == null ? 0 : _channel.move(battle.id, intent);
      },
      acknowledgedSeq: () => _view.me?.lastIntentSeq ?? 0,
      onInputLatency: (ms) => telemetry.inputLatency(ms.toDouble()),
    )..start();
    _gate = BattleSnapshotGate(_channel.profileId);
    _game = DodgeGame(view: _view, profiles: _profiles);
    _controls.cameraAngle = () => _game.cameraAngle;
    _controls.swordsman = () => _view.me?.isSwordsman ?? false;
    _game.viewShift = () => _controls.viewShift;
    _music = ref.read(battleMusicProvider);

    _client = ref.read(battleClientProvider);
    _rating = BattleRatingPoller(getRating: _client.getRating, myId: _channel.profileId);
    _join = BattleJoinFlow(
      init: (battleId) => _client.init(battleId, widget.training, _join.isEntering),
      getProperties: _client.getProperties,
      sendStart: _channel.start,
      onProperties: (properties) {
        _channel.properties[properties.id] = properties;
        if (!properties.isTerminal) unawaited(_music.play(this, properties.id, properties.musicTracks));
      },
    );

    _subscription = _channel.messages.listen(_onBattle);
    _startSubscription = _channel.startResults.listen(_join.onStartResult);
    _channel.onConnectionLost = _onConnectionLost;
    WidgetsBinding.instance.addObserver(this);
    if (_tutorial case final tutorial?) {
      _pointTutorial = ref.read(newcomerProvider);
      tutorial.addListener(() => _pointTutorial = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(ref.read(newcomerProvider.notifier).trainingVisited());
      });
    }
    _join.begin(battleId: widget.battleId);
  }

  /// Приложение свернули — ввод сброшен, серверу уходит сигнал остановки.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _sender.stopNow();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _probes.dispose();
    _leaveCurrent();
    _sender.stop();
    _subscription?.cancel();
    _startSubscription?.cancel();
    _reconnect.dispose();
    _join.dispose();
    _rating.dispose();
    _tutorial?.dispose();
    // Экран зрителя (TASK-113) открывается раньше, чем закрывается этот: чужой обработчик не трогаем.
    if (_channel.onConnectionLost == _onConnectionLost) _channel.onConnectionLost = null;
    unawaited(_music.stop(this));
    _view.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onBattle(BattleState battle) {
    // После «Заново» сокет может ещё получать прежнюю битву — в том числе ту же,
    // куда игрок возвращается (TASK-33): до приёма engine её снимки не показываются.
    if (!_gate.accepts(battle, battleId: _join.battleId, stage: _join.stage.value)) return;

    _reconnect.snapshot();
    _downAt = switch (battle.participant(_channel.profileId)) {
      final me? when battle.isDown(me) => _downAt ?? DateTime.now(),
      _ => null,
    };
    _view.value = battle;
    if (_view.me case final me? when me.isActive) _tutorial?.observe(me, DateTime.now());
    // В бою за базы вместо рейтинга — базы (TASK-237).
    _rating.delay = _channel.delay;
    if (!battle.hasBases) _rating.watch(battle.id);
    _loadProfiles(battle);
    _feedback(battle);
  }

  /// Подгружает профили новых участников, чтобы нарисовать их ник и аватарку.
  /// Профили кэшируются на сессию приложения (profileProvider): боты пула и
  /// знакомые игроки не запрашиваются повторно. Ошибка загрузки не мешает игре:
  /// участник остаётся обычным кружком без подписи.
  void _loadProfiles(BattleState battle) {
    for (final participant in battle.participants) {
      final profileId = participant.profileId;
      if (!_profiles.markRequested(profileId)) continue;

      unawaited(
        ref
            .read(profileProvider(ProfileId(profileId)).future)
            .then((profile) => _profiles.set(profileId, avatar: profile.avatar, nickname: profile.nickname.value))
            // Не загрузился — запросим снова не раньше чем через retryAfter.
            .catchError((Object _) => _profiles.markFailed(profileId)),
      );
    }
  }

  void _feedback(BattleState battle) {
    final me = battle.participant(_channel.profileId);
    final lives = me?.lives;
    final feedback = ref.read(eventFeedbackServiceProvider);

    final respawned = lives != null && _lastLives != null && me!.respawns > _lastRespawns;
    _lastRespawns = me?.respawns ?? 0;

    if (battle.isMelee && me != null) {
      // Выбывание слышно сразу, а не при возвращении (TASK-262).
      if (lives! < (_lastLives ?? 0)) feedback.execute(battle.isDown(me) ? const LoseEvent() : const RejectMoveEvent());
    } else if (respawned) {
      feedback.execute(const LoseEvent());
    } else if (lives != null && _lastLives != null && lives < _lastLives!) {
      feedback.execute(me!.isActive ? const RejectMoveEvent() : const LoseEvent());
    }
    _lastLives = lives;

    final broken = _swordBreaks.observe(me);
    if (broken > 0) ref.read(swordBreakSoundProvider).play(broken);
  }

  void _onConnectionLost() {
    if (!mounted) return;
    unawaited(ref.read(serverStatusProvider.notifier).check());
    _reconnect.lost();
  }

  /// Соединение снова есть: в идущем бою engine держит место, ещё не вошли — вход начинается заново.
  void _resume() {
    final battleId = _join.battleId;

    if (_view.value == null) {
      _join.begin(battleId: battleId);
    } else if (battleId != null) {
      _channel.start(battleId);
    }
  }

  void _onReconnectFailed() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = S.of(context).connectionLost;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Явный выход — всегда по HTTP battle/leave (TASK-19): matchmaking освобождает
  /// место и передаёт выход в engine на любой стадии, включая принятого, но ещё
  /// не подключившегося игрока.
  void _leaveCurrent() {
    final battle = _view.value;
    final battleId = battleToLeave(
      battleId: _join.battleId,
      stage: _join.stage.value,
      viewBattleId: battle?.id,
      viewTerminal: battle?.isTerminal ?? false,
      meActive: _view.me?.isActive == true,
    );

    if (battleId != null) unawaited(_client.leave(battleId).catchError((Object _) {}));
  }

  /// Куда «Заново»: из выбранного боя (TASK-100) — в него же, пока он идёт; иначе — подбор.
  String? get _restartBattleId {
    final battle = _view.value;
    return widget.battleId != null && battle != null && !battle.isTerminal ? battle.id : null;
  }

  void _restart() {
    final battleId = _restartBattleId;
    _leaveCurrent();
    _gate.begin();
    _controls.reset();
    _showRating = false;
    _lastLives = null;
    _swordBreaks.reset();
    _view.value = null;
    _join.begin(battleId: battleId);
    _focusNode.requestFocus();
  }

  void _exit() => Navigator.of(context).maybePop();

  /// Игрок выбыл, а бой идёт — остаться зрителем (TASK-113); «назад» — туда, откуда пришёл в игру.
  void _watch(String battleId) => Navigator.of(context).pushReplacementNamed('/battle/watch', arguments: battleId);

  /// Идёт бой и игрок в нём активен — работает управление.
  bool get _playing {
    final battle = _view.value;
    final me = _view.me;
    return battle != null && battle.isStarted && me != null && me.isActive;
  }

  // Клавиатура для десктопа и веба — раскладка в KeyboardBindings.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    _controls.keyboardMove = KeyboardBindings.move(keys);
    _controls.keyboardAim = KeyboardBindings.aim(keys);

    if (event is KeyDownEvent) {
      switch (KeyboardBindings.action(event.logicalKey)) {
        case GameKeyAction.toggleRating:
          if (_playing) setState(() => _showRating = !_showRating);
        case GameKeyAction.upgrade:
          if (_playing && (_view.me?.canUpgrade ?? false)) _controls.requestUpgrade();
        case null:
          break;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKey,
      onFocusChange: (focused) {
        if (!focused) _controls.releaseKeyboard();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ArenaCanvas(game: _game),
          ValueListenableBuilder<BattleState?>(
            valueListenable: _view,
            builder: (context, battle, _) {
              if (battle == null) {
                return ValueListenableBuilder<BattleJoinStage>(
                  valueListenable: _join.stage,
                  builder: (context, stage, _) {
                    final battleId = _join.battleId;
                    if (stage == BattleJoinStage.queued && battleId != null) {
                      return WaitingPanel(key: ValueKey(battleId), onExit: _exit);
                    }
                    if (stage == BattleJoinStage.cancelled) {
                      return GameOverPanel(title: s.battleCancelled, onRestart: _restart, onExit: _exit);
                    }
                    if (stage == BattleJoinStage.rejected) {
                      return GameOverPanel(title: s.battleJoinFailed, onRestart: null, onExit: _exit);
                    }
                    if (stage == BattleJoinStage.unavailable) {
                      // Из битвы не выходим: повторный вход заново отправит приём в engine (TASK-17).
                      return GameOverPanel(title: s.battleUnavailable, onRestart: () => _join.begin(battleId: _join.isEntering ? _join.battleId : null), onExit: _exit);
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                );
              }

              if (battle.status == BattleStatus.cancelled || battle.status == BattleStatus.timeout) {
                return GameOverPanel(title: s.battleCancelled, onRestart: _restart, onExit: _exit);
              }

              if (!battle.isStarted && !battle.isTerminal) {
                return const Center(child: CircularProgressIndicator());
              }

              // Победа (TASK-179): имя победителя — всем, и в лобби.
              if (battle.championId case final champion?) {
                return WinnerPanel(name: () => _profiles.nicknameOf(champion), onExit: _exit, rating: _ratingTable(battle));
              }

              final me = _view.me;

              if (battle.winnerTeam > 0) {
                final mine = _view.side;
                return WinnerPanel(
                  name: () => null,
                  title: battle.winnerTeam == mine ? s.teamVictory : s.teamDefeat,
                  color: GamePalette.team(battle.winnerTeam, mine),
                  onExit: _exit,
                  rating: _ratingTable(battle),
                );
              }

              if (battle.isTerminal || me == null || !me.isActive) {
                return GameOverPanel(
                  title: me?.state == ParticipantState.eliminated
                      ? (battle.baseOf(me!.team)?.isBroken ?? false ? s.baseDestroyed : s.gameEliminated)
                      : s.gameOver,
                  onRestart: _restart,
                  onExit: _exit,
                  rating: _ratingTable(battle),
                  onWatch: battle.isTerminal ? null : () => _watch(battle.id),
                );
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  _buildControls(me),
                  GameHud(
                    players: battle.activeCount,
                    lives: me.lives,
                    remainingMs: battle.remainingMs,
                    onBack: _exit,
                    onRating: () => setState(() => _showRating = !_showRating),
                    standing: battle.hasBases
                        ? TeamsBoard(bases: battle.bases, myTeam: _view.side)
                        : ValueListenableBuilder<List<BattleRatingRow>>(
                            valueListenable: _rating.rating,
                            builder: (context, rows, _) => Standing(rows: rows, myId: _channel.profileId, profiles: _profiles),
                          ),
                  ),
                  if (_downAt case final at? when battle.isDown(me)) RespawnCountdown(since: at, delay: battle.respawnDelay),
                  if (_tutorial case final tutorial?) _tutorialPanel(tutorial),
                  if (_showRating) RatingOverlay(onClose: () => setState(() => _showRating = false), child: _ratingTable(battle)),
                ],
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _reconnect.active,
            builder: (context, active, _) => active ? ReconnectOverlay(onExit: _exit) : const SizedBox.shrink(),
          ),
          BattleMaintenanceBanner(battle: _view),
        ],
      ),
    );
  }

  /// Таблица рейтинга текущей битвы; обновляется по опросу свойств.
  Widget _ratingTable(BattleState battle) {
    if (battle.hasBases) return TeamsBoard(bases: battle.bases, myTeam: _view.side, large: true);

    return ValueListenableBuilder<List<BattleRatingRow>>(
      valueListenable: _rating.rating,
      builder: (context, rows, _) => RatingTable(rows: rows, myId: _channel.profileId, profiles: _profiles, items: !battle.isMelee),
    );
  }

  /// Стоя — под верхней панелью; лёжа там сам игрок, поэтому внизу между стиками.
  Widget _tutorialPanel(Tutorial tutorial) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final panel = TutorialPanel(tutorial: tutorial, pointed: _pointTutorial);

    return SafeArea(
      child: landscape
          ? Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(widthFactor: 0.34, child: Column(mainAxisSize: MainAxisSize.min, children: [panel, const SizedBox(height: 8)])),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(12, 140, 12, 0),
              child: Align(alignment: Alignment.topCenter, child: panel),
            ),
    );
  }

  /// Левый джойстик — движение; справа стик: у стрелка — броня (TASK-258), у мечника — обзор, в ближнем бою — взгляд (TASK-262).
  /// Оружие берётся касанием лутбокса (TASK-55; в тренировке над кнопкой — описание).
  Widget _buildControls(BattleParticipant me) {
    // Описание предмета рядом — только в тренировке (TASK-55, TASK-79: любой предмет).
    final weapon = widget.training ? WeaponPickPrompt.nearby(me, _view.value?.pickups ?? const []) : null;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final zoneHeight = constraints.maxHeight * 0.55;
          return Stack(
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                width: constraints.maxWidth / 2,
                height: zoneHeight,
                child: VirtualJoystick(onChanged: (o) => _controls.leftStick = Vec2(o.dx, o.dy)),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                width: constraints.maxWidth / 2,
                height: zoneHeight,
                child: VirtualJoystick(
                  key: const ValueKey('rightStick'),
                  color: Colors.amberAccent,
                  onChanged: (o) => _controls.rightStick = Vec2(o.dx, o.dy),
                  onTap: _controls.requestPick,
                ),
              ),
              if (me.canUpgrade)
                Positioned(
                  right: 0,
                  width: constraints.maxWidth / 2,
                  bottom: UpgradeButton.bottom(zoneHeight),
                  child: Center(child: UpgradeButton(onPressed: _controls.requestUpgrade)),
                ),
              if (weapon != null)
                Positioned(
                  right: 40,
                  bottom: zoneHeight + 8,
                  child: WeaponPickPrompt(key: const ValueKey('weaponPickPrompt'), pickup: weapon, me: me),
                ),
              if (me.primary case final primary?)
                Positioned(
                  right: 8,
                  bottom: zoneHeight / 2 - 11,
                  child: (_view.value?.isMelee ?? false)
                      ? MeleeBadge(damage: _view.value!.meleeDamage + me.power)
                      : PrimaryWeaponBadge(weapon: primary, power: me.badgePower),
                ),
              // Справа на этой высоте — ближайшие к победе (TASK-184).
              PositionedDirectional(
                start: 12,
                end: 180,
                top: 52,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: EffectsBar(effects: me.effects, now: DateTime.now(), swordsman: me.isSwordsman),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
