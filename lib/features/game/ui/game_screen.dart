import 'dart:async';

import 'package:flame/game.dart';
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
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/infrastructure/telemetry/client_telemetry_probes.dart';
import 'package:front/features/game/presentation/intent_sender.dart';
import 'package:front/features/game/presentation/keyboard_bindings.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/battle_rating_poller.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/ui/widgets/aim_slider.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/game_over_panel.dart';
import 'package:front/features/game/ui/widgets/touch_button.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/features/game/ui/widgets/waiting_panel.dart';
import 'package:front/features/profile/providers/profile_provider.dart';
import 'package:front/infrastructure/audio/app_music_controller_provider.dart';
import 'package:front/infrastructure/audio/music_controller.dart';
import 'package:front/infrastructure/feedback/event_feedback_service_provider.dart';
import 'package:front/infrastructure/feedback/events/lose_event.dart';
import 'package:front/infrastructure/feedback/events/reject_move_event.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Экран сетевой битвы. Входит в бой по HTTP (initBattle, свойства битвы), подключается
/// к сформированной битве по streaming, отображает снимки арены и отправляет намерения.
/// Мир считается на сервере.
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channel = ref.watch(battleChannelProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: channel.when(
        data: (channel) => _BattleArena(channel: channel),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(S.of(context).error(error), style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(S.of(context).gameBackToLobby),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BattleArena extends ConsumerStatefulWidget {
  final BattleChannel channel;

  const _BattleArena({required this.channel});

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
  late final MusicController _music;
  final FocusNode _focusNode = FocusNode();
  StreamSubscription<BattleState>? _subscription;
  StreamSubscription<BattleStartResult>? _startSubscription;
  late final BattleClient _client;
  late final BattleJoinFlow _join;
  late final BattleRatingPoller _rating;

  /// Таблица рейтинга поверх арены открыта.
  bool _showRating = false;

  /// Битвы, снимки которых больше не показываются (после «Заново» сокет
  /// может ещё получать прежнюю битву).
  final Set<String> _abandoned = {};

  int? _lastLives;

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
    _game = DodgeGame(view: _view, profiles: _profiles);
    _controls.cameraAngle = () => _game.cameraAngle;
    _music = ref.read(musicControllerProvider)..play();

    _client = ref.read(battleClientProvider);
    _rating = BattleRatingPoller(getProperties: _client.getProperties);
    _join = BattleJoinFlow(
      init: _client.init,
      getProperties: _client.getProperties,
      sendStart: _channel.start,
      onProperties: (properties) => _channel.properties[properties.id] = properties,
    );

    _subscription = _channel.messages.listen(_onBattle);
    _startSubscription = _channel.startResults.listen(_join.onStartResult);
    _channel.onConnectionLost = _onConnectionLost;
    WidgetsBinding.instance.addObserver(this);
    _join.begin();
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
    _join.dispose();
    _rating.dispose();
    _channel.onConnectionLost = null;
    _music.stop();
    _view.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onBattle(BattleState battle) {
    // После «Заново» сокет может ещё получать прежнюю битву.
    if (_abandoned.contains(battle.id) || battle.id != _join.battleId) return;

    _view.value = battle;
    _rating.watch(battle.id);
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

    if (lives != null && _lastLives != null && lives < _lastLives!) {
      feedback.execute(me!.isActive ? const RejectMoveEvent() : const LoseEvent());
    }
    _lastLives = lives;
  }

  void _onConnectionLost() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = S.of(context).connectionLost;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Явный выход: из идущей битвы — по streaming (место освобождается для добора),
  /// из очереди или битвы, куда игрок принят, но не подключился, — по HTTP.
  void _leaveCurrent() {
    final battleId = _join.battleId;
    if (battleId == null) return;

    final battle = _view.value;
    if (battle != null && battle.id == battleId) {
      if (!battle.isTerminal && _view.me?.isActive == true) _channel.leave(battleId);
      return;
    }

    final stage = _join.stage.value;
    if (stage == BattleJoinStage.queued || stage == BattleJoinStage.connecting) {
      unawaited(_client.leave(battleId).catchError((Object _) {}));
    }
  }

  void _restart() {
    final battleId = _join.battleId;
    _leaveCurrent();
    if (battleId != null) _abandoned.add(battleId);
    _controls.reset();
    _showRating = false;
    _lastLives = null;
    _view.value = null;
    _join.begin();
    _focusNode.requestFocus();
  }

  void _exit() => Navigator.of(context).maybePop();

  /// Идёт бой и игрок в нём активен — работает управление.
  bool get _playing {
    final battle = _view.value;
    final me = _view.me;
    return battle != null && battle.isStarted && me != null && me.isActive;
  }

  /// «Ближайшая цель»: сервер переключает цель на ближайшего врага, камера
  /// поворачивается за целью.
  void _nearestTarget() => _controls.requestNearestTarget();

  // Клавиатура для десктопа и веба — раскладка в KeyboardBindings.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    _controls.keyboardMove = KeyboardBindings.move(keys);
    _controls.keyboardAim = KeyboardBindings.aim(keys);

    if (event is KeyDownEvent) {
      switch (KeyboardBindings.action(event.logicalKey)) {
        case GameKeyAction.fire:
          if (_playing) _controls.requestFire();
        case GameKeyAction.nextTarget:
          if (_playing) _controls.requestNextTarget();
        case GameKeyAction.nearestTarget:
          if (_playing) _nearestTarget();
        case GameKeyAction.toggleRating:
          if (_playing) setState(() => _showRating = !_showRating);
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
          GameWidget(game: _game),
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

              final me = _view.me;
              if (battle.isTerminal || me == null || !me.isActive) {
                return GameOverPanel(
                  title: me?.state == ParticipantState.eliminated ? s.gameEliminated : s.gameOver,
                  onRestart: _restart,
                  onExit: _exit,
                  rating: _ratingTable(),
                );
              }

              return Stack(
                fit: StackFit.expand,
                children: [
                  _buildControls(),
                  GameHud(
                    players: battle.activeCount,
                    lives: me.lives,
                    onBack: _exit,
                    onRating: () => setState(() => _showRating = !_showRating),
                  ),
                  if (_showRating) _ratingOverlay(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Таблица рейтинга текущей битвы; обновляется по опросу свойств.
  Widget _ratingTable() {
    return ValueListenableBuilder<List<BattleRatingRow>>(
      valueListenable: _rating.rating,
      builder: (context, rows, _) => RatingTable(rows: rows, myId: _channel.profileId, profiles: _profiles),
    );
  }

  /// Рейтинг поверх арены во время боя: нажатие вне таблицы закрывает её.
  Widget _ratingOverlay() {
    return GestureDetector(
      key: const ValueKey('ratingOverlay'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _showRating = false),
      child: ColoredBox(
        color: Colors.black45,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 440, maxHeight: MediaQuery.sizeOf(context).height * 0.7),
              child: Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(S.of(context).gameRating, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Flexible(child: _ratingTable()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final zoneHeight = constraints.maxHeight * 0.55;
          final sliderWidth = (constraints.maxWidth / 2 - 32).clamp(120.0, 280.0);
          return Stack(
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                width: constraints.maxWidth / 2,
                height: zoneHeight,
                child: VirtualJoystick(onChanged: (o) => _controls.leftStick = Vec2(o.dx, o.dy)),
              ),
              // Справа: ползунок смещения выстрела, следующая цель ▲ / ближайшая цель ◎, выстрел.
              Positioned(
                right: 16,
                bottom: 16,
                width: sliderWidth,
                height: 64,
                child: AimSlider(onChanged: (v) => _controls.aimSlider = v),
              ),
              Positioned(
                right: 16,
                bottom: 16 + 64 + 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TouchButton(
                      key: const ValueKey('fire'),
                      icon: Icons.bolt,
                      color: Colors.orangeAccent,
                      size: 72,
                      onPressed: _controls.requestFire,
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TouchButton(
                          key: const ValueKey('targetFarther'),
                          icon: Icons.keyboard_arrow_up,
                          color: Colors.amberAccent,
                          onPressed: _controls.requestNextTarget,
                        ),
                        const SizedBox(height: 8),
                        TouchButton(
                          key: const ValueKey('targetNearest'),
                          icon: Icons.my_location,
                          color: Colors.amberAccent,
                          onPressed: _nearestTarget,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
