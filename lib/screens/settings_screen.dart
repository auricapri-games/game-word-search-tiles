import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import 'legal_screen.dart' as local_legal;

const String _phaseKey = 'word_search_phase';
const String _bestScoreKey = 'word_search_best_score';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sound = true;
  bool _haptics = true;

  Future<void> _resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_phaseKey);
    await prefs.remove(_bestScoreKey);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progresso apagado.'),
        backgroundColor: AppColors.background,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text,
      ),
      extendBodyBehindAppBar: true,
      body: JungleBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
            children: <Widget>[
              SettingsToggle(
                label: 'Som',
                value: _sound,
                onChanged: (bool v) => setState(() => _sound = v),
              ),
              SettingsToggle(
                label: 'Vibracao',
                value: _haptics,
                onChanged: (bool v) => setState(() => _haptics = v),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: AppColors.accent.withOpacity(0.4),
                    ),
                  ),
                  tileColor: AppColors.background.withOpacity(0.4),
                  leading: const Icon(Icons.delete_outline,
                      color: AppColors.accent),
                  title: const Text(
                    'Apagar progresso',
                    style: TextStyle(color: AppColors.text),
                  ),
                  onTap: _resetProgress,
                ),
              ),
              const SizedBox(height: 12),
              const LocalStorageNotice(),
              LegalLink(
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) =>
                        const local_legal.LegalScreenWrapper(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
