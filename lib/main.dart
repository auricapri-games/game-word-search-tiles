import 'package:flutter/material.dart';

import 'ds/app_colors.dart';

void main() {
  runApp(const GameWordSearchTilesApp());
}

class GameWordSearchTilesApp extends StatelessWidget {
  const GameWordSearchTilesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caca Palavras',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      home: const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text(
            'Caca Palavras — building...',
            style: TextStyle(color: AppColors.text, fontSize: 22),
          ),
        ),
      ),
    );
  }
}
