import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/features/game/domain/battle_list_item.dart';
import 'package:front/features/game/domain/battle_rating.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/infrastructure/api/battle_client.dart';
import 'package:front/features/game/infrastructure/api/battle_client_provider.dart';
import 'package:front/features/game/infrastructure/battle_channel.dart';
import 'package:front/features/game/infrastructure/battle_channel_provider.dart';
import 'package:front/features/game/presentation/battle_heat.dart';
import 'package:front/features/game/presentation/battle_rating_poller.dart';
import 'package:front/features/game/presentation/battle_reconnect.dart';
import 'package:front/features/game/presentation/battle_view.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/participant_profiles.dart';
import 'package:front/features/game/presentation/spectator_mode.dart';
import 'package:front/features/game/presentation/watched_player.dart';
import 'package:front/features/game/ui/widgets/arena_canvas.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/game_over_panel.dart';
import 'package:front/features/game/ui/widgets/kill_feed.dart';
import 'package:front/features/game/ui/widgets/maintenance_banner.dart';
import 'package:front/features/game/ui/widgets/next_battle_panel.dart';
import 'package:front/features/game/ui/widgets/rating_table.dart';
import 'package:front/features/game/ui/widgets/reconnect_overlay.dart';
import 'package:front/features/game/ui/widgets/standing.dart';
import 'package:front/features/game/ui/widgets/strength_badge.dart';
import 'package:front/features/game/ui/widgets/teams_board.dart';
import 'package:front/features/game/ui/widgets/spectator_bar.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/profile/providers/profile_provider.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/features/game/presentation/combat_sounds.dart';
import 'package:front/infrastructure/audio/soundtrack.dart';
import 'package:front/infrastructure/audio/soundtrack_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/server_status/server_banner.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// Экран зрителя (TASK-99): бой глазами выбранного участника, без управления.
/// Зритель места в бою не занимает и в рейтинг не попадает.
class SpectatorScreen extends ConsumerWidget {
  final String battleId;

  /// Бой открыт из списка приватных: следующий — оттуда же (TASK-200).
  final bool private;

  const SpectatorScreen({super.key, required this.battleId, this.private = false});

  /// Что открыть вместо боя [current]: самый новый из идущих. Закончившийся бой пропускается —
  /// сервер мог ещё не убрать его из списка; не открывшийся вовремя пробуем снова (TASK-206).
  static String? nextId(Iterable<BattleListItem> items, String current, {required bool ended}) =>
      items.where((item) => !ended || item.id != current).firstOrNull?.id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ref.watch(battleChannelProvider).when(
        data: (channel) => _Spectator(channel: channel, battleId: battleId, private: private),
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

class _Spectator extends ConsumerStatefulWidget {
  final BattleChannel channel;
  final String battleId;
  final bool private;

  const _Spectator({required this.channel, required this.battleId, required this.private});

  @override
  ConsumerState<_Spectator> createState() => _SpectatorState();
}

class _SpectatorState extends ConsumerState<_Spectator> {
  /// Сколько ждать первого снимка, прежде чем сказать, что боя нет.
  static const Duration waitLimit = Duration(seconds: 15);

  late final BattleView _view = BattleView('', viewerId: widget.channel.profileId);
  final ParticipantProfiles _profiles = ParticipantProfiles();
  final WatchedPlayer _watched = WatchedPlayer();
  late final SpectatorMode _mode;
  late final DodgeGame _game = DodgeGame(view: _view, profiles: _profiles, spectator: true);
  late final BattleClient _client;
  late final Soundtrack _music;
  late final CombatSounds _sounds;
  final BattleHeat _heat = BattleHeat();
  late final BattleRatingPoller _rating;
  late final BattleReconnect _reconnect = BattleReconnect(
    connect: widget.channel.reconnect,
    resume: () => widget.channel.watch(widget.battleId),
    awaitsSnapshot: () => !(_view.value?.isTerminal ?? false),
    onFailed: _onReconnectFailed,
  );
  StreamSubscription<BattleState>? _subscription;
  Timer? _retry;

  /// Свойства перечитываются не чаще раза в секунду: новые доходят до gateway не сразу.
  Timer? _refresh;
  final Stopwatch _waiting = Stopwatch()..start();
  bool _unavailable = false;

  /// Сервер сообщил, что бой закончился; иначе [_unavailable] — только не дождались снимков.
  bool _ended = false;
  bool _showRating = false;

  /// «Чистый экран» (TASK-296): органов управления нет, нажатие возвращает их.
  bool _clean = false;

  @override
  void initState() {
    super.initState();
    _client = ref.read(battleClientProvider);
    _music = ref.read(soundtrackProvider)..onSong = widget.channel.music;
    _sounds = ref.read(combatSoundsProvider)..reset();
    ref.listenManual(settingProvider.select((setting) => setting.musicMode), (_, _) => unawaited(_music.modeChanged()));
    _mode = ref.read(spectatorModeProvider)..addListener(_onMode);
    _onMode();
    _rating = BattleRatingPoller(getRating: _client.getRating);
    _subscription = widget.channel.messages.listen(_onBattle);
    widget.channel.onConnectionLost = _onConnectionLost;
    widget.channel.onArenaChanged = _onArenaChanged;
    unawaited(_connect());
  }

  @override
  void dispose() {
    _mode.removeListener(_onMode);
    if (_clean) _showSystemPanels(true);
    _retry?.cancel();
    _subscription?.cancel();
    _reconnect.dispose();
    _rating.dispose();
    unawaited(_music.stop(this));
    if (widget.channel.onConnectionLost == _onConnectionLost) widget.channel.onConnectionLost = null;
    if (widget.channel.onArenaChanged == _onArenaChanged) widget.channel.onArenaChanged = null;
    _refresh?.cancel();
    _view.dispose();
    super.dispose();
  }

  /// Карта боя по HTTP (в снимках её нет) и подписка на снимки; раз в секунду, пока они не пойдут.
  Future<void> _connect() async {
    try {
      final properties = await _client.getProperties(widget.battleId);
      if (!mounted) return;
      if (properties != null && properties.isTerminal) return setState(() => _unavailable = _ended = true);
      if (properties != null && properties.hasMap) {
        widget.channel.properties[widget.battleId] = properties;
        widget.channel.watch(widget.battleId);
        unawaited(_music.play(this, properties.id, properties.musicTracks));
      }
    } catch (_) {
      // Сеть или сервер: следующая попытка через секунду.
    }
    if (!mounted || _view.value != null) return;
    // Бой моложе задержки (TASK-255): первый снимок придёт, когда она пройдёт.
    if (_waiting.elapsed >= waitLimit + widget.channel.delay) return setState(() => _unavailable = true);
    _retry = Timer(const Duration(seconds: 1), () {
      if (_view.value == null) unawaited(_connect());
    });
  }

  void _onArenaChanged(String battleId) {
    if (battleId != widget.battleId || (_refresh?.isActive ?? false)) return;

    _refresh = Timer(const Duration(seconds: 1), () async {
      try {
        final properties = await _client.getProperties(battleId);
        if (!mounted || properties == null) return;
        widget.channel.properties[battleId] = properties;
        // Песни могли сменить (TASK-284).
        if (!properties.isTerminal) unawaited(_music.play(this, properties.id, properties.musicTracks));
      } catch (_) {
        // Следующий снимок попросит снова.
      }
    });
  }

  void _onBattle(BattleState battle) {
    if (battle.id != widget.battleId) return;

    final id = _watched.update(battle, DateTime.now());
    if (id != null) _view.follow(id);
    _reconnect.snapshot();
    _view.value = battle;
    _sounds.observe(battle, _view.me);
    _music.setHeat(this, _heat.observe(battle, _view.me, DateTime.now()));
    // В бою за базы вместо рейтинга — базы (TASK-237).
    _rating.delay = widget.channel.delay;
    if (!battle.hasBases) _rating.watch(battle.id);
    _loadProfiles(battle);
  }

  void _loadProfiles(BattleState battle) {
    for (final participant in battle.participants) {
      final profileId = participant.profileId;
      if (!_profiles.markRequested(profileId)) continue;

      unawaited(
        ref
            .read(profileProvider(ProfileId(profileId)).future)
            .then((profile) => _profiles.set(profileId, avatar: profile.avatar, nickname: profile.nickname.value))
            .catchError((Object _) => _profiles.markFailed(profileId)),
      );
    }
  }

  void _onConnectionLost() {
    if (!mounted) return;
    unawaited(ref.read(serverStatusProvider.notifier).check());
    _reconnect.lost();
  }

  void _onReconnectFailed() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = S.of(context).connectionLost;
    _exit();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  void _onMode() => _game.shadows = _mode.shadows;

  void _setClean(bool clean) {
    setState(() {
      _clean = clean;
      _showRating = false;
    });
    _showSystemPanels(!clean);
  }

  /// Часы, связь и кнопки телефона.
  void _showSystemPanels(bool shown) =>
      unawaited(SystemChrome.setEnabledSystemUIMode(shown ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky));

  void _switch(String? id) {
    if (id != null) _view.follow(id);
  }

  void _exit() => Navigator.of(context).maybePop();

  Future<String?> _findNext() async {
    final list = await _client.list(private: widget.private);
    return SpectatorScreen.nextId(list.items, widget.battleId, ended: _ended || (_view.value?.isTerminal ?? false));
  }

  /// Следующий бой (TASK-200) — вместо этого экрана: «назад» ведёт туда же, откуда пришёл зритель.
  Widget _next({required String Function() title, bool victory = false, Widget? rating}) => NextBattlePanel(
    title: title,
    victory: victory,
    rating: rating,
    find: _findNext,
    onNext: (id) => Navigator.of(context).pushReplacementNamed(
      widget.private ? '/battle/watch-private' : '/battle/watch',
      arguments: id,
    ),
    onExit: _exit,
  );

  Widget _ratingTable(BattleState battle) => battle.hasBases
      ? TeamsBoard(bases: battle.bases, myTeam: _view.side, large: true)
      : ValueListenableBuilder<List<BattleRatingRow>>(
    valueListenable: _rating.rating,
    builder: (context, rows, _) => RatingTable(rows: rows, myId: _view.myId, profiles: _profiles, items: !battle.isMelee),
  );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        ArenaCanvas(game: _game),
        ValueListenableBuilder<BattleState?>(
          valueListenable: _view,
          builder: (context, battle, _) {
            if (battle == null) {
              return _unavailable
                  ? _next(title: () => s.watchUnavailable)
                  : Stack(
                      children: [
                        const Center(child: CircularProgressIndicator()),
                        SafeArea(
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: _exit,
                          ),
                        ),
                      ],
                    );
            }

            if (battle.championId case final champion?) {
              return _next(
                title: () => s.battleWinner(_profiles.nicknameOf(champion) ?? '…'),
                victory: true,
                rating: _ratingTable(battle),
              );
            }

            if (battle.winnerTeam > 0) {
              // У зрителя своей команды нет — кто победил, по именам.
              return _next(
                title: () => s.battleWinner([
                  for (final p in battle.participants)
                    if (p.team == battle.winnerTeam && p.isActive) _profiles.nicknameOf(p.profileId) ?? '…',
                ].take(3).join(', ')),
                victory: true,
                rating: _ratingTable(battle),
              );
            }

            if (battle.isTerminal) {
              return _next(title: () => s.gameOver, rating: _ratingTable(battle));
            }

            final watched = _view.me;
            return Stack(
              fit: StackFit.expand,
              children: [
                GameHud(
                  lives: watched != null && watched.isActive ? watched.lives : 0.0,
                  strength: StrengthBadge(battle: battle, fighter: watched),
                  remainingMs: battle.remainingMs,
                  onBack: _clean ? null : _exit,
                  onRating: _clean ? null : () => setState(() => _showRating = !_showRating),
                  teams: battle.hasBases && !_clean ? TeamsBoard(bases: battle.bases, myTeam: _view.side) : null,
                  kills: KillFeed(battle: battle, view: _view, profiles: _profiles),
                  standing: battle.hasBases || _clean
                      ? null
                      : ValueListenableBuilder<List<BattleRatingRow>>(
                            valueListenable: _rating.rating,
                            builder: (context, rows, _) => Standing(rows: rows, myId: _view.myId, profiles: _profiles),
                          ),
                ),
                SpectatorBar(
                  name: _profiles.nicknameOf(_view.myId) ?? '',
                  onPrevious: () => _switch(_watched.previous()),
                  onNext: () => _switch(_watched.next()),
                  hasShadows: battle.isMelee,
                  clean: _clean,
                  onClean: () => _setClean(true),
                ),
                if (_clean)
                  GestureDetector(key: const ValueKey('leaveClean'), behavior: HitTestBehavior.opaque, onTap: () => _setClean(false)),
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
    );
  }
}
