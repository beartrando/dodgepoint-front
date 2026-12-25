import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// «Восстанавливаем связь» поверх арены (TASK-196); можно не ждать и выйти.
class ReconnectOverlay extends ConsumerWidget {
  final VoidCallback onExit;

  const ReconnectOverlay({super.key, required this.onExit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final offline = ref.watch(serverStatusProvider) == ServerState.noInternet;

    return ColoredBox(
      key: const Key('reconnectOverlay'),
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              offline ? s.noInternet : s.reconnecting,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onExit, child: Text(s.gameBackToLobby)),
          ],
        ),
      ),
    );
  }
}
