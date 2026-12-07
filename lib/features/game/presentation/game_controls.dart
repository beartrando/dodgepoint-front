import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

/// Состояние ввода: экранные контролы и клавиатура пишут, отправитель намерений читает.
///
/// Левый стик — движение относительно экрана (переводится в мировое по углу камеры).
/// Правый стик (DODGEPOINT-37) — стрельба: по горизонтали поворот выстрелов
/// относительно цели, по вертикали заряд способностей (вверх — слот «вверх»).
/// Разовых действий нет: цель выбирает сервер, способности срабатывают по шкале.
class GameControls {
  /// Текущий угол камеры (мир повёрнут так, что цель вверху); 0 — без поворота.
  double Function() cameraAngle = () => 0;

  Vec2 _leftStick = Vec2.zero;
  Vec2 _rightStick = Vec2.zero;
  Vec2 _keyboardMove = Vec2.zero;
  Vec2 _keyboardAim = Vec2.zero;

  /// Монотонные часы для задержки ввода, мс.
  static final Stopwatch _clock = Stopwatch()..start();

  /// Когда начался ввод, ещё не ушедший в пакет (мс по [_clock]); null — такого нет.
  int? _inputStartedAt;

  /// Ввод появился после покоя — отметить начало ввода.
  void _inputStarted() => _inputStartedAt ??= _clock.elapsedMilliseconds;

  bool get _idle =>
      _leftStick == Vec2.zero && _keyboardMove == Vec2.zero && _rightStick == Vec2.zero && _keyboardAim == Vec2.zero;

  void _set(Vec2 value, void Function(Vec2) assign) {
    if (_idle && value != Vec2.zero) _inputStarted();
    assign(value);
  }

  /// Задержка от начала ввода до отправки пакета, мс (DODGEPOINT-32); забирает
  /// отметку. null — с прошлой отправки нового ввода не было.
  int? takeInputLatencyMs() {
    final startedAt = _inputStartedAt;
    _inputStartedAt = null;
    return startedAt == null ? null : _clock.elapsedMilliseconds - startedAt;
  }

  /// Левый стик, экранные оси (x вправо, y вниз).
  set leftStick(Vec2 v) => _set(v, (v) => _leftStick = v);

  /// Правый стик, экранные оси (x вправо, y вниз).
  set rightStick(Vec2 v) => _set(v, (v) => _rightStick = v);

  set keyboardMove(Vec2 v) => _set(v, (v) => _keyboardMove = v);

  /// Правый стик с клавиатуры, экранные оси.
  set keyboardAim(Vec2 v) => _set(v, (v) => _keyboardAim = v);

  /// Намерение на ближайший срок.
  BattleIntent takeIntent() {
    final aim = _rightStick != Vec2.zero ? _rightStick : _keyboardAim;

    return BattleIntent(
      move: CameraRotation.screenToWorld((_leftStick + _keyboardMove).clampLength(1), cameraAngle()),
      // Экранная ось Y вниз, а «вверх» правого стика — положительный заряд.
      aim: Vec2(aim.x, -aim.y).clampLength(1),
    );
  }

  /// Клавиатура больше не доставляет события (фокус ушёл с экрана битвы, окно
  /// свернули): отпускание клавиш не придёт — движение и прицел с клавиатуры
  /// сбрасываются, иначе игрок продолжал бы ехать сам. Экранные стики не трогаются.
  void releaseKeyboard() {
    _keyboardMove = Vec2.zero;
    _keyboardAim = Vec2.zero;
  }

  void reset() {
    _leftStick = Vec2.zero;
    _rightStick = Vec2.zero;
    _keyboardMove = Vec2.zero;
    _keyboardAim = Vec2.zero;
    _inputStartedAt = null;
  }
}
