import 'package:flutter/material.dart';
import 'package:front/features/game/ui/game_screen.dart';
import 'package:front/features/history/ui/battle_details_screen.dart';
import 'package:front/features/history/ui/battle_history_screen.dart';
import 'package:front/features/home/ui/home_screen.dart';
import 'package:front/features/profile/ui/profile_screen.dart';
import 'package:front/features/setting/ui/settings_screen.dart';

final appRouter = <String, WidgetBuilder>{
  '/': (context) => const HomeScreen(),
  '/settings': (context) => SettingsScreen(),
  '/profile': (context) => const ProfileScreen(),
  '/battle': (context) => const GameScreen(),
  '/battle/no-bots': (context) => const GameScreen(noBots: true),
  '/battle/training': (context) => const GameScreen(training: true),
  // TASK-59: история боёв и участники боя (аргумент — id боя).
  '/history': (context) => const BattleHistoryScreen(),
  '/history/details': (context) => BattleDetailsScreen(
    battleId: ModalRoute.of(context)!.settings.arguments as String,
  ),
};
