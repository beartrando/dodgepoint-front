import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Как зритель смотрит бой (TASK-288). Живёт дольше экрана: следующий бой откроется так же.
class SpectatorMode extends ChangeNotifier {
  bool _auto = false;
  bool _shadows = false;

  /// Кого показывать, выбирает приложение.
  bool get auto => _auto;
  set auto(bool value) {
    if (value == _auto) return;
    _auto = value;
    notifyListeners();
  }

  /// Видно только то, что видит наблюдаемый.
  bool get shadows => _shadows;
  set shadows(bool value) {
    if (value == _shadows) return;
    _shadows = value;
    notifyListeners();
  }
}

final spectatorModeProvider = Provider<SpectatorMode>((ref) {
  final mode = SpectatorMode();
  ref.onDispose(mode.dispose);
  return mode;
});
