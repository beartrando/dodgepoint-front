import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ServerState { online, serverDown, noInternet }

/// Доступен ли сервер (TASK-196). Запрос не прошёл — сервер проверяется сразу, и если молчит,
/// дальше раз в [interval], пока не ответит.
class ServerStatus extends StateNotifier<ServerState> {
  static const Duration interval = Duration(seconds: 5);

  /// Сервер отвечает.
  final Future<bool> Function() probe;

  /// На устройстве есть сеть.
  final Future<bool> Function() hasNetwork;

  Timer? _timer;
  Future<void>? _checking;

  ServerStatus({required this.probe, required this.hasNetwork}) : super(ServerState.online);

  /// Проверить сейчас: старт, неудачный запрос, кнопка «Повторить».
  Future<void> check() => _checking ??= _check().whenComplete(() => _checking = null);

  Future<void> _check() async {
    _timer?.cancel();

    final online = await _ask(probe);
    final next = online ? ServerState.online : (await _ask(hasNetwork) ? ServerState.serverDown : ServerState.noInternet);
    if (!mounted) return;

    state = next;
    if (!online) _timer = Timer(interval, check);
  }

  static Future<bool> _ask(Future<bool> Function() question) async {
    try {
      return await question();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
