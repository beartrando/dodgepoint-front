import 'dart:math' as math;

import 'package:front/features/game/domain/battle_intent.dart';
import 'package:front/features/game/domain/vec2.dart';
import 'package:front/features/game/presentation/camera_rotation.dart';

/// Состояние ввода: экранные контролы и клавиатура пишут, отправитель намерений читает.
///
/// Левый стик — движение относительно экрана (переводится в мировое по углу камеры).
/// Правый стик и стрелки: у стрелка поворачивают броню (TASK-258), стреляет и целится сервер. Карта, поворачиваясь,
/// тянет броню за собой, даже если стик держат (TASK-280);
/// с мечами (TASK-134) сдвигают обзор ([viewShift]), на сервер это не уходит.
///
/// Стрелки (правый стик с клавиатуры, DODGEPOINT-38) действуют плавно: удержание
/// доводит отклонение до упора за [keyboardAimRampUp] с; отпускание возвращает
/// в центр за [keyboardAimRampDown] с.
class GameControls {
  /// Сколько секунд удержания стрелки до полного отклонения.
  static const double keyboardAimRampUp = 0.6;

  /// За сколько секунд отклонение с клавиатуры возвращается из упора в центр.
  static const double keyboardAimRampDown = 0.2;

  /// Отклонение правого стика меньше этого — обзор и броня на месте.
  static const double fireDeadZone = 0.2;

  /// Стик, повёрнутый меньше этого, рад, считается неподвижным: палец на экране дрожит.
  static const double armorHold = 0.15;

  /// Монотонные часы, мс (в тестах подменяются).
  final int Function() _nowMs;

  GameControls({int Function()? nowMs}) : _nowMs = nowMs ?? (() => _clock.elapsedMilliseconds);

  /// Вызывается при тапе «взять» и апгрейде: отправитель шлёт пакет сразу, не дожидаясь таймера.
  void Function()? onPick;

  bool _pick = false;
  bool _upgrade = false;

  /// Текущий угол камеры (мир повёрнут так, что цель вверху); 0 — без поворота.
  double Function() cameraAngle = () => 0;

  /// Оружие игрока — мечи: правый стик сдвигает обзор (TASK-134), а не броню.
  bool Function() swordsman = () => false;

  Vec2 _leftStick = Vec2.zero;
  Vec2 _rightStick = Vec2.zero;
  Vec2 _keyboardMove = Vec2.zero;
  /// Куда тянут нажатые стрелки.
  Vec2 _keyboardAim = Vec2.zero;

  /// Текущее плавное отклонение с клавиатуры и когда оно пересчитано (мс).
  Vec2 _keyboardAimSmooth = Vec2.zero;
  int? _keyboardAimAt;

  /// Монотонные часы для задержки ввода, мс.
  static final Stopwatch _clock = Stopwatch()..start();

  /// Когда начался ввод, ещё не ушедший в пакет (мс по [_clock]); null — такого нет.
  int? _inputStartedAt;

  /// Ввод появился после покоя — отметить начало ввода.
  void _inputStarted() => _inputStartedAt ??= _nowMs();

  bool get _idle =>
      _leftStick == Vec2.zero &&
      _keyboardMove == Vec2.zero &&
      _rightStick == Vec2.zero &&
      _keyboardAim == Vec2.zero;

  void _set(Vec2 value, void Function(Vec2) assign) {
    if (_idle && value != Vec2.zero) _inputStarted();
    assign(value);
  }

  /// Задержка от начала ввода до отправки пакета, мс (DODGEPOINT-32); забирает
  /// отметку. null — с прошлой отправки нового ввода не было.
  int? takeInputLatencyMs() {
    final startedAt = _inputStartedAt;
    _inputStartedAt = null;
    return startedAt == null ? null : _nowMs() - startedAt;
  }

  /// Левый стик, экранные оси (x вправо, y вниз).
  set leftStick(Vec2 v) => _set(v, (v) => _leftStick = v);

  /// Правый стик, экранные оси (x вправо, y вниз).
  set rightStick(Vec2 v) => _set(v, (v) => _rightStick = v);

  set keyboardMove(Vec2 v) => _set(v, (v) => _keyboardMove = v);

  /// Правый стик с клавиатуры (куда тянут нажатые стрелки), экранные оси.
  /// Отклонение догоняет его плавно ([keyboardAimRampUp]).
  set keyboardAim(Vec2 v) => _set(v, (v) {
        if (_keyboardAim == Vec2.zero && _keyboardAimSmooth == Vec2.zero) _keyboardAimAt = _nowMs();
        _keyboardAim = v;
      });

  /// Плавное отклонение с клавиатуры на сейчас: к цели — со скоростью разгона,
  /// к центру (отпускание, смена стороны) — со скоростью возврата.
  Vec2 _smoothKeyboardAim() {
    final now = _nowMs();
    final dt = (now - (_keyboardAimAt ?? now)) / 1000;
    _keyboardAimAt = now;
    double step(double current, double target) {
      final away = target != 0 && (current == 0 || current.sign == target.sign) && target.abs() > current.abs();
      final rate = away ? 1 / keyboardAimRampUp : 1 / keyboardAimRampDown;
      final next = current + (target - current).sign * rate * dt;
      return (target - current).abs() <= rate * dt ? target : next;
    }

    _keyboardAimSmooth = Vec2(step(_keyboardAimSmooth.x, _keyboardAim.x), step(_keyboardAimSmooth.y, _keyboardAim.y));
    return _keyboardAimSmooth;
  }

  /// Тап «взять оружие»: уходит в ближайшем намерении один раз.
  void requestPick() {
    if (_idle) _inputStarted();
    _pick = true;
    onPick?.call();
  }

  /// Нажата кнопка апгрейда (TASK-179): уходит в ближайшем намерении один раз.
  void requestUpgrade() {
    if (_idle) _inputStarted();
    _upgrade = true;
    onPick?.call();
  }

  /// Отклонение правого стика (или стрелок), экранные оси, длина 0..1.
  Vec2 _aim() {
    final keyboard = _smoothKeyboardAim();
    // Мёртвая зона — только у экранного стика: у стрелок дрожания нет, разгон плавный.
    final stick = _rightStick.length < fireDeadZone ? Vec2.zero : _rightStick;
    return (_rightStick != Vec2.zero ? stick : keyboard).clampLength(1);
  }

  /// Сдвиг обзора от игрока (TASK-134): экранные оси, длина 0..1 (1 — до упора).
  /// Только с мечами; иначе ноль.
  Vec2 get viewShift => swordsman() ? _aim() : Vec2.zero;

  /// Куда на экране указывал стик, когда его повернули в последний раз, и угол камеры тогда; null — отпущен.
  (Vec2 stick, double angle)? _armorHeld;

  /// Куда повернуть броню, мировые оси. Стик двигают — броня там, куда он указывает на экране; держат неподвижно —
  /// считается от прежнего угла камеры, и броня поворачивается вместе с картой (TASK-280).
  Vec2 _armor() {
    final aim = swordsman() ? Vec2.zero : _aim();
    if (aim == Vec2.zero) {
      _armorHeld = null;
      return Vec2.zero;
    }
    var held = _armorHeld;
    if (held == null || _between(held.$1, aim) >= armorHold) held = _armorHeld = (aim, cameraAngle());

    return CameraRotation.screenToWorld(aim, held.$2);
  }

  static double _between(Vec2 a, Vec2 b) => math.atan2(a.x * b.y - a.y * b.x, a.x * b.x + a.y * b.y).abs();

  /// Намерение на ближайший срок; тап «взять» и апгрейд забираются.
  BattleIntent takeIntent() {
    final pick = _pick;
    final upgrade = _upgrade;
    _pick = false;
    _upgrade = false;
    return BattleIntent(
      armor: _armor(),
      pick: pick,
      upgrade: upgrade,
      move: CameraRotation.screenToWorld(
        (_leftStick + _keyboardMove).clampLength(1),
        cameraAngle(),
      ),
    );
  }

  /// Клавиатура больше не доставляет события (фокус ушёл с экрана битвы, окно
  /// свернули): отпускание клавиш не придёт — движение, обзор и броня с клавиатуры
  /// сбрасываются, иначе игрок продолжал бы ехать сам. Экранные стики не трогаются.
  void releaseKeyboard() {
    _keyboardMove = Vec2.zero;
    _keyboardAim = Vec2.zero;
    _keyboardAimSmooth = Vec2.zero;
  }

  void reset() {
    _leftStick = Vec2.zero;
    _rightStick = Vec2.zero;
    _keyboardMove = Vec2.zero;
    _keyboardAim = Vec2.zero;
    _keyboardAimSmooth = Vec2.zero;
    _armorHeld = null;
    _pick = false;
    _upgrade = false;
    _inputStartedAt = null;
  }
}
