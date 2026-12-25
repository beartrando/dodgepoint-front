import 'dart:async';

import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Бой, за которым наблюдал зритель, закончился (TASK-200): итог и вопрос, смотреть ли следующий.
/// Через [stay] секунд или по кнопке — ищет бой ([find]) и открывает его ([onNext]); боёв нет —
/// ждёт, пока появится. «В лобби» ([onExit]) — отказ.
class NextBattlePanel extends StatefulWidget {
  static const int stay = 10;

  /// Как часто искать бой, пока его нет, с.
  static const int searchEvery = 3;

  /// Итог; спрашивается каждую секунду: ник победителя может ещё загружаться.
  final String Function() title;
  final bool victory;

  /// Id следующего боя; null — идущих боёв нет.
  final Future<String?> Function() find;
  final ValueChanged<String> onNext;
  final VoidCallback onExit;
  final Widget? rating;

  const NextBattlePanel({
    super.key,
    required this.title,
    required this.find,
    required this.onNext,
    required this.onExit,
    this.victory = false,
    this.rating,
  });

  @override
  State<NextBattlePanel> createState() => _NextBattlePanelState();
}

class _NextBattlePanelState extends State<NextBattlePanel> {
  int _left = NextBattlePanel.stay;
  int _waited = 0;
  bool _searching = false;
  bool _done = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left > 1) return setState(() => _left--);
      if (_left == 1) return _go();
      if (++_waited % NextBattlePanel.searchEvery == 0) unawaited(_search());
    });
  }

  @override
  void dispose() {
    _done = true;
    _timer.cancel();
    super.dispose();
  }

  void _go() {
    setState(() => _left = 0);
    unawaited(_search());
  }

  Future<void> _search() async {
    if (_searching || _done) return;
    _searching = true;

    String? id;
    try {
      id = await widget.find();
    } catch (_) {
      // Сеть или сервер: следующая попытка через searchEvery секунд.
    }
    _searching = false;
    if (id != null) _finish(() => widget.onNext(id!));
  }

  /// Один раз: отказ и найденный бой могут совпасть.
  void _finish(VoidCallback action) {
    if (_done) return;
    _done = true;
    _timer.cancel();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final waiting = _left == 0;

    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.victory) const Icon(Icons.emoji_events, size: 48, color: Color(0xFFFFC94D)),
                Text(widget.title(), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                if (widget.rating != null) ...[
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 420, maxHeight: MediaQuery.sizeOf(context).height * 0.35),
                    child: widget.rating,
                  ),
                ],
                const SizedBox(height: 24),
                Text(waiting ? s.nextBattleWaiting : s.nextBattleQuestion, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    if (!waiting) ElevatedButton(onPressed: _go, child: Text('${s.battleWatch} ($_left)')),
                    OutlinedButton(onPressed: () => _finish(widget.onExit), child: Text(s.gameBackToLobby)),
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
