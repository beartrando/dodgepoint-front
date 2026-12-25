import 'package:flutter/material.dart';
import 'package:front/features/battle_list/ui/battle_list_screen.dart';
import 'package:front/features/game/ui/game_screen.dart';
import 'package:front/features/game/ui/spectator_screen.dart';
import 'package:front/features/history/ui/battle_details_screen.dart';
import 'package:front/features/history/ui/battle_history_screen.dart';
import 'package:front/features/home/ui/home_screen.dart';
import 'package:front/features/profile/ui/profile_screen.dart';
import 'package:front/features/setting/ui/settings_screen.dart';

final appRouter = <String, WidgetBuilder>{
  '/': (context) => const HomeScreen(),
  '/settings': (context) => SettingsScreen(),
  '/profile': (context) => const ProfileScreen(),
  '/battle/training': (context) => const GameScreen(training: true),
  // TASK-100: список активных боёв, свой бой и вход в выбранный (аргумент — id боя).
  '/battles': (context) => const BattleListScreen(),
  '/battle/create': (context) => const GameScreen(create: true),
  '/battle/create-no-bots': (context) => const GameScreen(create: true, noBots: true),
  '/battle/join': (context) => GameScreen(battleId: ModalRoute.of(context)!.settings.arguments as String),
  // TASK-99: зритель (аргумент — id боя).
  '/battle/watch': (context) => SpectatorScreen(battleId: ModalRoute.of(context)!.settings.arguments as String),
  '/battle/watch-private': (context) =>
      SpectatorScreen(battleId: ModalRoute.of(context)!.settings.arguments as String, private: true),
  // TASK-59: история боёв и участники боя (аргумент — id боя).
  '/history': (context) => const BattleHistoryScreen(),
  '/history/details': (context) => BattleDetailsScreen(
    battleId: ModalRoute.of(context)!.settings.arguments as String,
  ),
};
