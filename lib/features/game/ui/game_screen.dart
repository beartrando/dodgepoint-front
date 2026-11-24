import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/flame/dodge_game.dart';
import 'package:front/features/game/presentation/game_controls.dart';
import 'package:front/features/game/ui/widgets/aim_slider.dart';
import 'package:front/features/game/ui/widgets/game_hud.dart';
import 'package:front/features/game/ui/widgets/game_over_panel.dart';
import 'package:front/features/game/ui/widgets/touch_button.dart';
import 'package:front/features/game/ui/widgets/virtual_joystick.dart';
import 'package:front/infrastructure/audio/app_music_controller_provider.dart';
import 'package:front/infrastructure/audio/music_controller.dart';
import 'package:front/infrastructure/feedback/event_feedback_service_provider.dart';
import 'package:front/infrastructure/feedback/events/feedback_event.dart';
import 'package:front/infrastructure/feedback/events/lose_event.dart';
import 'package:front/infrastructure/feedback/events/reject_move_event.dart';
import 'package:front/infrastructure/feedback/events/win_event.dart';

/// Local single-player game screen. All gameplay runs on the client.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final GameControls _controls;
  late final GameSession _session;
  late final DodgeGame _game;
  late final MusicController _music;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controls = GameControls();
    _session = GameSession()..onEvent = _onGameEvent;
    _game = DodgeGame(session: _session, controls: _controls);
    _music = ref.read(musicControllerProvider);
    _music.play();
  }

  @override
  void dispose() {
    _session.onEvent = null;
    _music.stop();
    _game.hud.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onGameEvent(GameEvent event) {
    final FeedbackEvent? feedback = switch (event) {
      GameEvent.playerHit => const RejectMoveEvent(),
      GameEvent.levelStarted when _session.level > 1 => const WinEvent(),
      GameEvent.gameOver => const LoseEvent(),
      _ => null,
    };
    if (feedback != null) {
      ref.read(eventFeedbackServiceProvider).execute(feedback);
    }
  }

  // Keyboard is a convenience for desktop browsers:
  // WASD — move, ↑/↓ — switch target, ←/→ — shot offset, Space — fire.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    double axis(LogicalKeyboardKey neg, LogicalKeyboardKey pos) =>
        (keys.contains(pos) ? 1.0 : 0.0) - (keys.contains(neg) ? 1.0 : 0.0);

    _controls.keyboardMove = Vec2(
      axis(LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyD),
      axis(LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyS),
    ).clampLength(1);
    _controls.keyboardAim = axis(
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    );

    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _controls.requestTargetStep(1);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _controls.requestTargetStep(-1);
      } else if (event.logicalKey == LogicalKeyboardKey.space) {
        _controls.requestFire();
      }
    }
    return KeyEventResult.handled;
  }

  void _restart() {
    _game.restart();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GameWidget(game: _game),
            ValueListenableBuilder<GameHudState>(
              valueListenable: _game.hud,
              builder: (context, hud, _) {
                if (hud.isGameOver) {
                  return GameOverPanel(
                    level: hud.level,
                    onRestart: _restart,
                    onExit: () => Navigator.of(context).maybePop(),
                  );
                }
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildControls(),
                    GameHud(
                      level: hud.level,
                      lives: hud.lives,
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final zoneHeight = constraints.maxHeight * 0.55;
          final sliderWidth = (constraints.maxWidth / 2 - 32).clamp(
            120.0,
            280.0,
          );
          return Stack(
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                width: constraints.maxWidth / 2,
                height: zoneHeight,
                child: VirtualJoystick(
                  onChanged: (o) => _controls.leftStick = Vec2(o.dx, o.dy),
                ),
              ),
              // Right side: shot-offset slider, target switch ↑/↓, fire.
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
                          onPressed: () => _controls.requestTargetStep(1),
                        ),
                        const SizedBox(height: 8),
                        TouchButton(
                          key: const ValueKey('targetNearer'),
                          icon: Icons.keyboard_arrow_down,
                          color: Colors.amberAccent,
                          onPressed: () => _controls.requestTargetStep(-1),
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
