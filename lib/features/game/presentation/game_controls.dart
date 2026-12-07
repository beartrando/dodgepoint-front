import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

/// Состояние ввода: экранные контролы и клавиатура пишут, отправитель намерений читает.
/// Непрерывная часть (движение, прицел) берётся как есть, дискретные действия
/// (смена цели, выстрел) копятся и уходят по одному на намерение.
/// Движение задаётся относительно экрана и переводится в мировое по углу камеры.
class GameControls {
  /// Текущий угол камеры (мир повёрнут так, что цель вверху); 0 — без поворота.
  double Function() cameraAngle = () => 0;

  Vec2 _leftStick = Vec2.zero;
  double _aimSlider = 0;
  Vec2 _keyboardMove = Vec2.zero;
  double _keyboardAim = 0;

  int _pendingTargetSteps = 0;
  bool _pendingNearest = false;
  int _pendingFire = 0;

  /// Вызывается при дискретном действии — чтобы отправить его без ожидания тика.
  void Function()? onAction;

  /// Монотонные часы для задержки ввода, мс.
  static final Stopwatch _clock = Stopwatch()..start();

  /// Когда начался ввод, ещё не ушедший в пакет (мс по [_clock]); null — такого нет.
  int? _inputStartedAt;

  /// Движение появилось после покоя или нажато действие — отметить начало ввода.
  void _inputStarted() => _inputStartedAt ??= _clock.elapsedMilliseconds;

  bool get _moveIdle => _leftStick == Vec2.zero && _keyboardMove == Vec2.zero;

  /// Задержка от начала ввода до отправки пакета, мс (DODGEPOINT-32); забирает
  /// отметку. null — с прошлой отправки нового ввода не было.
  int? takeInputLatencyMs() {
    final startedAt = _inputStartedAt;
    _inputStartedAt = null;
    return startedAt == null ? null : _clock.elapsedMilliseconds - startedAt;
  }

  set leftStick(Vec2 v) {
    if (_moveIdle && v != Vec2.zero) _inputStarted();
    _leftStick = v;
  }

  /// Боковое смещение выстрела с экранного ползунка, -1..1.
  set aimSlider(double v) => _aimSlider = v;

  set keyboardMove(Vec2 v) {
    if (_moveIdle && v != Vec2.zero) _inputStarted();
    _keyboardMove = v;
  }

  set keyboardAim(double v) => _keyboardAim = v;

  /// Следующая, более дальняя цель. Шаги копятся: каждое нажатие — отдельный шаг.
  void requestNextTarget() {
    _inputStarted();
    _pendingTargetSteps++;
    onAction?.call();
  }

  /// Ближайшая цель. Несколько нажатий подряд — одно действие; шаги «дальше»,
  /// накопленные до нажатия, отменяются (ближайшая перекрывает их).
  void requestNearestTarget() {
    _inputStarted();
    _pendingTargetSteps = 0;
    _pendingNearest = true;
    onAction?.call();
  }

  void requestFire() {
    _inputStarted();
    _pendingFire++;
    onAction?.call();
  }

  /// Намерение на ближайший срок; забирает одно накопленное дискретное действие.
  BattleIntent takeIntent() {
    var switchTarget = TargetSwitch.none;
    if (_pendingNearest) {
      switchTarget = TargetSwitch.nearest;
      _pendingNearest = false;
    } else if (_pendingTargetSteps > 0) {
      switchTarget = TargetSwitch.next;
      _pendingTargetSteps--;
    }

    final fire = _pendingFire > 0;
    if (fire) _pendingFire--;

    return BattleIntent(
      move: CameraRotation.screenToWorld((_leftStick + _keyboardMove).clampLength(1), cameraAngle()),
      aimX: _aimSlider != 0 ? _aimSlider : _keyboardAim,
      switchTarget: switchTarget,
      fire: fire,
    );
  }

  /// Клавиатура больше не доставляет события (фокус ушёл с экрана битвы, окно
  /// свернули): отпускание клавиш не придёт — движение и прицел с клавиатуры
  /// сбрасываются, иначе игрок продолжал бы ехать сам. Экранные контролы и
  /// накопленные действия не трогаются.
  void releaseKeyboard() {
    _keyboardMove = Vec2.zero;
    _keyboardAim = 0;
  }

  void reset() {
    _leftStick = Vec2.zero;
    _aimSlider = 0;
    _keyboardMove = Vec2.zero;
    _keyboardAim = 0;
    _pendingTargetSteps = 0;
    _pendingNearest = false;
    _pendingFire = 0;
    _inputStartedAt = null;
  }
}
