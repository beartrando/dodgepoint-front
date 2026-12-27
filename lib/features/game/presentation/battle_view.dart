import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:front/features/game/domain/battle_state.dart';
import 'package:front/features/game/domain/vec2.dart';

/// Наблюдатель сглаживания (DODGEPOINT-32): что из работы [BattleView] видно
/// игроку как рывки. Все колбэки необязательны.
class BattleViewTelemetry {
  /// Поправка позиции участника при новом снимке, ед; snapped — показана сразу.
  final void Function(double distance, {required bool self, required bool snapped})? correction;

  /// Насколько отрисовка своего участника ушла от снимка, мс; clamped — упёрлась в предел.
  final void Function(double ms, {required bool clamped})? extrapolation;

  /// Снимок пришёл позже ожидаемого часами на ms (отрицательное — раньше).
  final void Function(double ms)? clockLateness;

  /// Часы сброшены из-за расхождения или перезапуска engine (не первый снимок битвы).
  final void Function()? clockReset;

  const BattleViewTelemetry({this.correction, this.extrapolation, this.clockLateness, this.clockReset});
}

/// Последний снимок битвы и «я» — источник данных для рендера и HUD.
///
/// Отрисовка по шкале времени мира (DODGEPOINT-16). Снимок шага симуляции
/// описывает мир на момент [BattleState.worldTime] по часам сервера. Клиент ведёт
/// свои часы воспроизведения: `часы = локальное время + сдвиг`. Позиция объекта —
/// позиция из снимка + скорость × (часы − время снимка). Время прихода снимка
/// только подстраивает сдвиг: быстро, если снимок пришёл раньше ожидаемого
/// (сеть разогналась), и медленно, если позже (задержка, пачка). Поэтому:
///  - задержка — часы идут, объекты едут по последней скорости, без замирания;
///  - пачка — снимки встают на свои места по времени мира, без скачков вперёд и назад;
///  - смена скорости за время задержки — поправка гасится за несколько кадров
///    ([correctionTau]), а не прыжком.
///
/// Правила: снимок со старым номером шага отбрасывается; снимок с tick == 0
/// (ответ на команду) часы не сбивает; смена битвы и большое расхождение
/// ([resetThreshold]: пауза, сворачивание) сбрасывают часы на текущий снимок.
class BattleView extends ValueNotifier<BattleState?> {
  /// Чьими глазами показан бой: свой участник, у зрителя — тот, за кем он наблюдает (TASK-99).
  String get myId => _myId;
  String _myId;

  /// Кто смотрит. У зрителя это не [myId]: он мог сам играть в этом бою и выбыть.
  final String viewerId;

  final BattleViewTelemetry? telemetry;

  BattleView(this._myId, {String? viewerId, this.telemetry}) : viewerId = viewerId ?? _myId, super(null);

  /// Команда, от которой считаются цвета (синяя), одна на весь бой: своя, а у постороннего зрителя —
  /// первого, за кем он наблюдал. Иначе команды перекрашивались бы при смене наблюдаемого. 0 — нет.
  int get side => _side;
  int _side = 0;

  /// Зритель переключился на участника [profileId].
  void follow(String profileId) {
    if (_myId == profileId) return;
    _myId = profileId;
    notifyListeners();
  }

  /// Дальше чем на столько секунд вперёд от снимка не дорисовываем: снимки
  /// перестали приходить — объекты не улетают.
  static const double maxExtrapolation = 0.25;

  /// Насколько назад от снимка можно показать объект (снимок пришёл раньше часов).
  static const double maxRewind = 0.1;

  /// Расхождение часов с сервером больше этого — сброс часов на текущий снимок, с.
  static const double resetThreshold = 0.5;

  /// Подстройка сдвига часов: к более раннему приходу — быстро, к позднему — медленно.
  static const double fastAdjust = 0.3;
  static const double slowAdjust = 0.02;

  /// За сколько секунд гаснет поправка позиции после нового снимка (в e раз).
  static const double correctionTau = 0.1;

  /// Расхождение больше этого (ед) — не поправка, а перемещение: показываем сразу.
  static const double snapDistance = 60;

  /// Длительность шага, если сервер не прислал время мира (старый engine), с.
  static const double fallbackTickSeconds = 0.05;

  /// Номер шага назад больше этого — engine перезапустился, а не старый снимок.
  static const int restartTickGap = 100;

  /// Сдвиг часов воспроизведения: время мира − локальное время, с. null — часов ещё нет.
  double? _offset;

  /// Время мира текущего снимка на шкале, с.
  double _snapshotWorld = 0;

  /// Номер шага последнего принятого снимка.
  int _lastTick = 0;

  /// Номер текущего снимка — для поправок позиций.
  int _version = 0;

  final Map<String, _Correction> _corrections = {};

  BattleParticipant? get me => value?.participant(myId);

  BattleParticipant? get target {
    final targetId = me?.targetId;
    return targetId == null ? null : value?.participant(targetId);
  }

  /// Новый снимок. Снимок со старым номером шага отбрасывается.
  @override
  set value(BattleState? state) {
    final previous = super.value;

    if (state == null) {
      _resetClock();
      super.value = null;
      return;
    }

    if (previous == null || previous.id != state.id) {
      _resetClock();
      _side = 0;
    }

    final local = _seconds(state.receivedAt);
    final world = _worldTime(state);

    if (world != null) {
      if (state.tick <= _lastTick) {
        if (_lastTick - state.tick < restartTickGap) return;
        _resetClock();
        telemetry?.clockReset?.call();
      }

      _lastTick = state.tick;
      final sample = world - local;
      final offset = _offset;

      // Снимок позже ожидаемого: время мира на часах больше времени снимка.
      if (offset != null) telemetry?.clockLateness?.call((offset - sample) * 1000);

      if (offset == null || (sample - offset).abs() > resetThreshold) {
        if (offset != null) telemetry?.clockReset?.call();
        _offset = sample;
      } else {
        _offset = offset + (sample - offset) * (sample > offset ? fastAdjust : slowAdjust);
      }

      _snapshotWorld = world;
    } else {
      // Снимок не с шага симуляции: показываем как есть «сейчас», часы не трогаем.
      final offset = _offset;
      _snapshotWorld = offset == null ? 0 : local + offset;
    }

    _version++;
    if (previous != null && state.hasBases) {
      // Появился у своей базы (TASK-209) — это перенос, даже недалеко: без плавной поправки.
      for (final p in state.participants) {
        final before = previous.participant(p.profileId);
        if (before != null && before.respawns != p.respawns) _corrections.remove(p.profileId);
      }
    }
    _corrections.removeWhere((_, c) => _version - c.version > 20);
    if (_side == 0) _side = state.participant(viewerId)?.team ?? state.participant(myId)?.team ?? 0;
    super.value = state;
  }

  /// Дальше чем на столько секунд от снимка вращение мечей не доворачивается: снимки перестали приходить.
  static const double maxSpinExtrapolation = 1.0;

  /// Время от снимка для вращения мечей (TASK-56): вращение равномерное, его можно считать
  /// и назад (снимок пришёл раньше часов), и дальше вперёд — без остановок на краях.
  /// Иначе мечи замирали, пока часы не догонят снимок или пока не придёт следующий.
  double spinAge(DateTime now) {
    final state = value;
    if (state == null) return 0;
    final offset = _offset;
    final nowSeconds = _seconds(now);
    final age = offset == null ? nowSeconds - _seconds(state.receivedAt) : nowSeconds + offset - _snapshotWorld;
    return age.clamp(-maxRewind, maxSpinExtrapolation);
  }

  /// Визуальная позиция объекта на часах воспроизведения: позиция + скорость ×
  /// (часы − время снимка) с плавным гашением поправки после нового снимка.
  /// [key] — id объекта (участник, снаряд); без него поправка не сглаживается.
  /// Только для отображения — состояние мира клиент не меняет.
  Vec2 extrapolate(Vec2 position, Vec2 velocity, DateTime now, {String? key}) {
    final state = value;
    if (state == null) return position;

    final nowSeconds = _seconds(now);
    final age = _age(_snapshotWorld, state.receivedAt, nowSeconds);
    final raw = position + velocity * age;

    if (key == myId) {
      telemetry?.extrapolation?.call(age * 1000, clamped: age <= -maxRewind || age >= maxExtrapolation);
    }

    if (key == null) return raw;

    final previous = _corrections[key];
    final correction = _Correction(_version, position, velocity, _snapshotWorld, state.receivedAt);

    if (previous == null) {
      _corrections[key] = correction;
      return raw;
    }

    if (previous.version == _version) {
      return raw + previous.errorAt(nowSeconds);
    }

    // Новый снимок: где объект был бы сейчас по прежнему снимку (с его поправкой) —
    // разница с новым положением гасится плавно; большое расхождение — перемещение.
    final before = previous.position +
        previous.velocity * _age(previous.snapshotWorld, previous.receivedAt, nowSeconds) +
        previous.errorAt(nowSeconds);
    final error = before - raw;

    // Поправки только участников: снарядов много, они забили бы выборку.
    if (telemetry?.correction != null && state.participant(key) != null) {
      telemetry!.correction!(error.length, self: key == myId, snapped: error.length >= snapDistance);
    }

    if (error.length < snapDistance) {
      correction
        ..error = error
        ..startedAt = nowSeconds;
    }

    _corrections[key] = correction;

    return raw + correction.errorAt(nowSeconds);
  }

  double _age(double snapshotWorld, DateTime receivedAt, double nowSeconds) {
    final offset = _offset;

    if (offset == null) {
      final age = nowSeconds - _seconds(receivedAt);
      return age.clamp(0.0, maxExtrapolation);
    }

    return (nowSeconds + offset - snapshotWorld).clamp(-maxRewind, maxExtrapolation);
  }

  void _resetClock() {
    _offset = null;
    _snapshotWorld = 0;
    _lastTick = 0;
    _corrections.clear();
  }

  /// Время мира снимка, с; null — снимок не с шага симуляции.
  static double? _worldTime(BattleState state) {
    if (state.tick <= 0) return null;
    if (state.worldTimeMs > 0) return state.worldTimeMs / 1000;
    return state.tick * fallbackTickSeconds;
  }

  static double _seconds(DateTime time) => time.microsecondsSinceEpoch / 1e6;
}

/// Объект по снимку, на котором он последний раз показан, и поправка к нему.
class _Correction {
  final int version;
  final Vec2 position;
  final Vec2 velocity;
  final double snapshotWorld;
  final DateTime receivedAt;

  /// Поправка в момент [startedAt]; дальше гаснет с постоянной [BattleView.correctionTau].
  Vec2 error = Vec2.zero;
  double startedAt = 0;

  _Correction(this.version, this.position, this.velocity, this.snapshotWorld, this.receivedAt);

  Vec2 errorAt(double nowSeconds) {
    if (error == Vec2.zero) return Vec2.zero;
    final elapsed = (nowSeconds - startedAt).clamp(0.0, double.infinity);
    return error * math.exp(-elapsed / BattleView.correctionTau);
  }
}
