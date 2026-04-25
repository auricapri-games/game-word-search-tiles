import 'package:flutter/material.dart';

import 'ds/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const GameWordSearchTilesApp());
}

class GameWordSearchTilesApp extends StatelessWidget {
  const GameWordSearchTilesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caca Palavras',
      theme: AppTheme.build(),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
