import 'dart:math' as math;

import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Поворот камеры «текущая цель всегда вверху». Камера Flame отображает мир как
/// `экран = R(−angle) · мир`, поэтому угол камеры = направление на врага + π/2.
class CameraRotation {
  const CameraRotation._();

  /// Угол камеры, при котором [to] оказывается строго над [from];
  /// null, если точки совпадают (направления нет).
  static double? targetUpAngle(Vec2 from, Vec2 to) {
    final d = to - from;
    if (d.lengthSquared < 1e-9) return null;
    return math.atan2(d.y, d.x) + math.pi / 2;
  }

  /// Поворот за целью (DODGEPOINT-38): критически демпфированная пружина по
  /// кратчайшей дуге. В отличие от экспоненциального сглаживания скорость поворота
  /// нарастает плавно — смена цели без рывка камеры, — и перелёта нет.
  /// [omega] — жёсткость, рад/с: поворот почти завершается за ≈ 4.7 / omega с.
  /// Точное решение — устойчиво при любом dt. Возвращает (угол, угловая скорость).
  static (double, double) spring(double angle, double velocity, double desired, double dt, double omega) {
    final x = normalize(angle - desired);
    final decay = math.exp(-omega * dt);
    final temp = (velocity + omega * x) * dt;
    return (normalize(desired + (x + temp) * decay), (velocity - omega * temp) * decay);
  }

  /// Ближайший активный враг; null — врагов нет.
  static BattleParticipant? nearestEnemy(Vec2 from, String myId, Iterable<BattleParticipant> participants) {
    BattleParticipant? nearest;
    var nearestD2 = double.infinity;
    for (final p in participants) {
      if (p.profileId == myId || !p.isActive) continue;
      final d2 = (p.position - from).lengthSquared;
      if (d2 < nearestD2) {
        nearest = p;
        nearestD2 = d2;
      }
    }
    return nearest;
  }

  /// Враг, на которого ориентирована камера (он вверху экрана), — текущая цель
  /// игрока [targetId] с сервера: камера поворачивается за сменой цели (↑/↓, тап,
  /// переназначение сервером). Пока цели нет (выбыла, а новую сервер ещё не
  /// прислал) — прежний враг камеры [currentId], если он активен, иначе ближайший.
  static BattleParticipant? focusEnemy(
    Vec2 from,
    String myId,
    Iterable<BattleParticipant> participants, {
    String? targetId,
    String? currentId,
  }) {
    for (final id in [targetId, currentId]) {
      if (id == null || id == myId) continue;
      for (final p in participants) {
        if (p.profileId == id && p.isActive) return p;
      }
    }
    return nearestEnemy(from, myId, participants);
  }

  /// Угол в диапазоне (−π, π].
  static double normalize(double angle) {
    var a = angle % (2 * math.pi);
    if (a > math.pi) a -= 2 * math.pi;
    return a;
  }

  /// Вектор, заданный относительно экрана (джойстик, клавиатура), — в мировые координаты.
  static Vec2 screenToWorld(Vec2 v, double angle) => v.rotated(angle);

  /// Мировой вектор — в экранные оси (без масштаба).
  static Vec2 worldToScreen(Vec2 v, double angle) => v.rotated(-angle);
}

/// Поворот камеры за целью (DODGEPOINT-38). Пока цель та же, камера следит
/// быстро ([trackOmega], ≈ 0.26 с) — враг не уходит из верха экрана. Сменился
/// соперник — маркер цели переходит мгновенно, а камера поворачивается к новому
/// в 10 раз плавнее ([switchOmega], ≈ 2.6 с); довернулась до [settled] рад —
/// снова быстрое слежение. К первому сопернику после входа камера тоже поворачивается
/// плавно, как к новому (TASK-167), а не прыжком.
class CameraTurn {
  static const double trackOmega = 18;
  static const double switchOmega = 1.8;
  static const double settled = 0.03;

  double angle = 0;
  double _velocity = 0;
  String? _focusId;
  bool _hasAngle = false;
  bool _switching = false;

  /// Сейчас идёт плавный поворот к новому сопернику.
  bool get isSwitching => _switching;

  /// Шаг dt: враг камеры [focusId], угол, при котором он вверху, — [desired]
  /// (null — врагов нет, угол сохраняется). Возвращает угол камеры.
  double update(String? focusId, double? desired, double dt) {
    if (desired == null) return angle;

    if (!_hasAngle || (focusId != _focusId && _focusId != null)) _switching = true;
    _hasAngle = true;

    final (a, v) = CameraRotation.spring(angle, _velocity, desired, dt, _switching ? switchOmega : trackOmega);
    angle = a;
    _velocity = v;
    if (_switching && CameraRotation.normalize(desired - angle).abs() < settled) _switching = false;
    _focusId = focusId;
    return angle;
  }
}
