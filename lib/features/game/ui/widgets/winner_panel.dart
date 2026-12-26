import 'dart:async';

import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Бой закончен победой (TASK-179): имя победителя и рейтинг. Через [stay] секунд игрок сам
/// возвращается в лобби ([onExit]), кнопкой — сразу.
class WinnerPanel extends StatefulWidget {
  static const int stay = 10;

  /// Ник победителя; null — профиль ещё загружается (спрашивается каждую секунду).
  final String? Function() name;

  /// Победила команда (TASK-209): итог вместо имени и её цвет.
  final String? title;
  final Color color;
  final VoidCallback onExit;
  final Widget? rating;

  const WinnerPanel({super.key, required this.name, required this.onExit, this.rating, this.title, this.color = const Color(0xFFFFC94D)});

  @override
  State<WinnerPanel> createState() => _WinnerPanelState();
}

class _WinnerPanelState extends State<WinnerPanel> {
  int _left = WinnerPanel.stay;
  bool _done = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= 1) return _exit();
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  /// Один раз: нажатие и конец отсчёта могут совпасть, а второй выход закрыл бы уже лобби.
  void _exit() {
    if (_done) return;
    _done = true;
    _timer.cancel();
    widget.onExit();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events, size: 48, color: widget.color),
                const SizedBox(height: 8),
                Text(
                  widget.title ?? s.battleWinner(widget.name() ?? '…'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (widget.rating != null) ...[
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 420, maxHeight: MediaQuery.sizeOf(context).height * 0.35),
                    child: widget.rating,
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _exit, child: Text('${s.gameBackToLobby} ($_left)')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
