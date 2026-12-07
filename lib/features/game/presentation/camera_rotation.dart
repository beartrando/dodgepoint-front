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

  /// Плавное приближение [current] к [desired] по кратчайшей дуге:
  /// экспоненциальное сглаживание с постоянной времени [tau] секунд.
  static double smooth(double current, double desired, double dt, double tau) {
    final diff = normalize(desired - current);
    if (tau <= 0) return normalize(current + diff);
    final k = 1 - math.exp(-dt / tau);
    return normalize(current + diff * k);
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
