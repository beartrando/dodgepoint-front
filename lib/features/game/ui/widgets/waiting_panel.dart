import 'dart:async';

import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Ожидание второго участника. Через [botDelay] автоматически подключается бот;
/// подключить его можно и сразу, или отменить автоподключение.
class WaitingPanel extends StatefulWidget {
  final VoidCallback onConnectBot;
  final VoidCallback onExit;
  final Duration botDelay;

  const WaitingPanel({
    super.key,
    required this.onConnectBot,
    required this.onExit,
    this.botDelay = const Duration(seconds: 5),
  });

  @override
  State<WaitingPanel> createState() => _WaitingPanelState();
}

class _WaitingPanelState extends State<WaitingPanel> {
  Timer? _timer;
  late int _secondsLeft = widget.botDelay.inSeconds;
  bool _botRequested = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        _connectBot();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  void _connectBot() {
    _cancelTimer();
    if (_botRequested) return;
    setState(() => _botRequested = true);
    widget.onConnectBot();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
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
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(s.waitingForRival, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (_timer != null) Text(s.aiWillConnectIn(_secondsLeft)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    if (!_botRequested)
                      ElevatedButton(onPressed: _connectBot, child: Text(s.connectAiNow)),
                    if (_timer != null)
                      TextButton(
                        onPressed: () => setState(_cancelTimer),
                        child: Text(s.cancelAiConnection),
                      ),
                    OutlinedButton(onPressed: widget.onExit, child: Text(s.gameBackToLobby)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
