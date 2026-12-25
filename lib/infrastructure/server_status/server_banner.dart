import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';
import 'package:front/infrastructure/server_status/server_status.dart';
import 'package:front/infrastructure/server_status/server_status_provider.dart';

/// Полоска «Сервер недоступен» с кнопкой «Повторить» (TASK-196); сервер отвечает — ничего.
class ServerBanner extends ConsumerWidget {
  const ServerBanner({super.key});

  static String? text(S s, ServerState state) => switch (state) {
    ServerState.online => null,
    ServerState.serverDown => s.serverUnavailable,
    ServerState.noInternet => s.noInternet,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final message = text(s, ref.watch(serverStatusProvider));
    if (message == null) return const SizedBox.shrink();

    return Material(
      key: const Key('serverBanner'),
      color: const Color(0xFFB71C1C),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
            TextButton(
              key: const Key('serverRetry'),
              onPressed: () => ref.read(serverStatusProvider.notifier).check(),
              child: Text(s.retry, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
