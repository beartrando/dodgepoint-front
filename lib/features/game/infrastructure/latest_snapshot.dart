import 'package:flutter/scheduler.dart';

/// За кадр показывается один снимок — последний (TASK-314). Пришёл первым после кадра — сразу, без задержки.
/// Телефон отстал, и снимки идут пачкой — ждёт только последний, прежние не собираются и не показываются:
/// иначе телефон показывал бы прошлое.
class LatestSnapshot {
  final void Function(void Function()) _onNextFrame;

  LatestSnapshot({void Function(void Function())? onNextFrame}) : _onNextFrame = onNextFrame ?? _nextFrame;

  static void _nextFrame(void Function() callback) => SchedulerBinding.instance.scheduleFrameCallback((_) => callback());

  (String, void Function())? _waiting;

  /// В этом кадре снимок уже показан.
  bool _shown = false;

  /// [show] собирает и показывает снимок битвы [battleId].
  void add(String battleId, void Function() show) {
    // Последний снимок другого боя не теряется: в нём может быть его итог.
    if (_waiting case (final id, final last)? when id != battleId) {
      _waiting = null;
      last();
    }
    if (_shown) {
      _waiting = (battleId, show);
      return;
    }
    _shown = true;
    _onNextFrame(_frame);
    show();
  }

  void _frame() {
    _shown = false;
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null) add(waiting.$1, waiting.$2);
  }
}
