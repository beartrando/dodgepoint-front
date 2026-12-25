import 'dart:async';

import 'package:flutter/foundation.dart';

/// Обрыв связи в бою (TASK-196): [limit] секунд возвращаемся в тот же бой, потом [onFailed].
class BattleReconnect {
  static const Duration limit = Duration(seconds: 30);
  static const Duration interval = Duration(seconds: 1);

  /// Открыть соединение заново.
  final Future<void> Function() connect;

  /// Соединение открыто: снова войти в бой (повторяется, пока не придёт снимок).
  final void Function() resume;

  /// Идёт бой, и связь восстановлена, только когда придёт его снимок; иначе хватает соединения.
  final bool Function() awaitsSnapshot;
  final VoidCallback onFailed;

  /// Связь восстанавливается.
  final ValueNotifier<bool> active = ValueNotifier(false);

  Timer? _next;
  Timer? _deadline;
  bool _connected = false;
  bool _connecting = false;
  bool _disposed = false;

  BattleReconnect({required this.connect, required this.resume, required this.awaitsSnapshot, required this.onFailed});

  /// Связь оборвалась (в том числе снова, пока восстанавливали).
  void lost() {
    if (_disposed) return;
    _connected = false;
    if (active.value) return;

    active.value = true;
    _deadline = Timer(limit, () {
      _stop();
      onFailed();
    });
    unawaited(_attempt());
  }

  /// Пришёл снимок боя.
  void snapshot() {
    if (active.value && _connected) _stop();
  }

  Future<void> _attempt() async {
    if (!active.value || _connecting) return;

    if (!_connected) {
      _connecting = true;
      try {
        await connect();
        _connected = true;
      } catch (_) {
        // Сервер ещё не отвечает: следующая попытка через [interval].
      }
      _connecting = false;
      if (!active.value) return;
    }

    if (_connected) {
      final waits = awaitsSnapshot();
      resume();
      if (!waits) return _stop();
    }

    _next = Timer(interval, () => unawaited(_attempt()));
  }

  void _stop() {
    _next?.cancel();
    _deadline?.cancel();
    if (!_disposed) active.value = false;
  }

  void dispose() {
    _disposed = true;
    _next?.cancel();
    _deadline?.cancel();
    active.dispose();
  }
}
