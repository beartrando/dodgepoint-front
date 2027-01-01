import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Как зритель смотрит бой (TASK-288). Живёт дольше экрана: следующий бой откроется так же.
class SpectatorMode extends ChangeNotifier {
  bool _shadows = false;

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
