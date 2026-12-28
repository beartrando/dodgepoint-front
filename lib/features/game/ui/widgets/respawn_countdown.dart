import 'package:flutter/material.dart';

/// Выбыл в ближнем бою (TASK-262): через сколько секунд вернётся. Перерисовывается с каждым снимком.
class RespawnCountdown extends StatelessWidget {
  final DateTime since;

  /// Через сколько секунд после [since] возвращается.
  final double delay;

  const RespawnCountdown({super.key, required this.since, required this.delay});

  @override
  Widget build(BuildContext context) {
    final left = delay - DateTime.now().difference(since).inMilliseconds / 1000;

    return IgnorePointer(
      child: Center(
        child: Text(
          '${left.ceil().clamp(1, 1 << 31)}',
          key: const ValueKey('respawnCountdown'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 96,
            fontWeight: FontWeight.w800,
            shadows: [Shadow(blurRadius: 12, color: Colors.black)],
          ),
        ),
      ),
    );
  }
}
