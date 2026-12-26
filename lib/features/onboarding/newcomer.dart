import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/app_game.dart';
import 'package:front/features/setting/infrastructure/setting_storage_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Новичок (TASK-224) — ещё не заходил в тренировку на этом телефоне: стрелка ведёт его туда, а там —
/// к обучению. Обучение — для Spin Sword Arena.
final newcomerProvider = StateNotifierProvider<Newcomer, bool>(
  (ref) => appGame == AppGame.spinSword ? Newcomer(ref.watch(sharedPreferencesProvider)) : Newcomer(null),
);

class Newcomer extends StateNotifier<bool> {
  static const _key = 'onboarding.trainingVisited';

  final SharedPreferences? _preferences;

  Newcomer(this._preferences) : super(_preferences != null && !(_preferences.getBool(_key) ?? false));

  Future<void> trainingVisited() async {
    if (!state) return;
    state = false;
    await _preferences?.setBool(_key, true);
  }
}
