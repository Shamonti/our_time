import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/session_repository.dart';
import 'screens/shell_screen.dart';
import 'services/timer_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await SessionRepository.open();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: repo),
        ChangeNotifierProvider(create: (_) => TimerController(prefs)),
      ],
      child: MaterialApp(
        title: 'Our Time',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const ShellScreen(),
      ),
    ),
  );
}
