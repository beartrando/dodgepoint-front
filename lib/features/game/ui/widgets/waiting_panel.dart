import 'package:flutter/material.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

/// Ожидание, пока matchmaking сформирует битву. Ботов зовёт сервер
/// (в каждой битве их 10, DODGEPOINT-14); игрок только ждёт или уходит в лобби.
class WaitingPanel extends StatelessWidget {
  final VoidCallback onExit;

  const WaitingPanel({super.key, required this.onExit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onExit, child: Text(s.gameBackToLobby)),
        ],
      ),
    );
  }
}
