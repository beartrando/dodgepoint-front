import 'package:front/features/game/domain/game_session.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Mutable input state written by the on-screen controls (and keyboard) and
/// read by the game loop every frame.
class GameControls {
  Vec2 _leftStick = Vec2.zero;
  double _aimSlider = 0;
  Vec2 _keyboardMove = Vec2.zero;
  double _keyboardAim = 0;

  int _pendingTargetSteps = 0;
  int _pendingFire = 0;

  set leftStick(Vec2 v) => _leftStick = v;

  /// Lateral shot offset from the on-screen slider, -1..1.
  set aimSlider(double v) => _aimSlider = v;

  set keyboardMove(Vec2 v) => _keyboardMove = v;

  set keyboardAim(double v) => _keyboardAim = v;

  /// +1 — next, farther target; -1 — previous, nearer target.
  void requestTargetStep(int direction) => _pendingTargetSteps += direction;

  void requestFire() => _pendingFire++;

  GameInput get input {
    final aim = _aimSlider != 0 ? _aimSlider : _keyboardAim;
    return GameInput(
      move: (_leftStick + _keyboardMove).clampLength(1),
      aimX: aim,
    );
  }

  /// Applies queued discrete commands to [session].
  void flushCommands(GameSession session) {
    while (_pendingTargetSteps != 0) {
      final step = _pendingTargetSteps.sign;
      session.switchTarget(step);
      _pendingTargetSteps -= step;
    }
    while (_pendingFire > 0) {
      session.fireButton();
      _pendingFire--;
    }
  }

  void reset() {
    _leftStick = Vec2.zero;
    _aimSlider = 0;
    _keyboardMove = Vec2.zero;
    _keyboardAim = 0;
    _pendingTargetSteps = 0;
    _pendingFire = 0;
  }
}
