import 'package:flutter/material.dart';
import 'package:front/features/main/ui/main_screen.dart';
import 'package:front/features/profile/ui/profile_screen.dart';

final appRouter = <String, WidgetBuilder>{
  '/': (context) => const MainScreen(),
  '/profile': (context) => const ProfileScreen(),
};
