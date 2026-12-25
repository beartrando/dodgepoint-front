import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/features/setting/application/setting_provider.dart';
import 'package:front/infrastructure/audio/audio_player.dart';
import 'package:front/infrastructure/feedback/config/audio_config.dart';

/// Звук ломающегося меча (TASK-181). Мечи ломаются сотнями в секунду, поэтому звучит не чаще раза
/// в [minGap]: сломалось много — громче, а не чаще. Проигрыватели свои, по очереди: звук не
/// обрывает ни себя, ни звук ранения.
class SwordBreakSound {
  static const Duration minGap = Duration(milliseconds: 90);

  /// Со скольких мечей разом — полная громкость.
  static const int loudest = 12;

  final List<AudioPlayer> players;
  final bool Function() enabled;
  final DateTime Function() now;

  DateTime? _last;
  int _next = 0;
  int _waiting = 0;

  SwordBreakSound({required this.players, required this.enabled, this.now = DateTime.now});

  static double volume(int broken) => 0.4 + 0.6 * ((broken - 1) / (loudest - 1)).clamp(0.0, 1.0);

  /// Сломалось [broken] мечей.
  void play(int broken) {
    if (!enabled()) return;

    final at = now();
    _waiting += broken;
    if (_last != null && at.difference(_last!) < minGap) return;

    final gap = _last == null ? null : at.difference(_last!);
    // Не прозвучавшие давно мечи к новому звуку не относятся.
    final count = gap != null && gap > minGap * 3 ? broken : _waiting;

    _last = at;
    _waiting = 0;
    unawaited(players[_next].play(AudioConfig.swordBreak, volume: volume(count)));
    _next = (_next + 1) % players.length;
  }
}

final swordBreakSoundProvider = Provider<SwordBreakSound>((ref) {
  final players = List.generate(3, (_) => AudioPlayer());
  ref.onDispose(() {
    for (final player in players) {
      unawaited(player.dispose());
    }
  });
  return SwordBreakSound(players: players, enabled: () => ref.read(settingProvider).effectsSoundEnabled.value);
});
