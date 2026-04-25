import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

/// Local wrapper that pins the game name into the shared LegalScreen.
class LegalScreenWrapper extends StatelessWidget {
  const LegalScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalScreen(gameName: 'Caca Palavras');
}
