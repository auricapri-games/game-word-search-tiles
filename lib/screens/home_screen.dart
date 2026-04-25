import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import '../widgets/secondary_button.dart';
import 'gameplay_screen.dart';
import 'legal_screen.dart' as local_legal;
import 'level_select_screen.dart';
import 'remove_ads_screen.dart';
import 'settings_screen.dart';

const String _bestScoreKey = 'word_search_best_score';
const String _phaseKey = 'word_search_phase';

/// Hero landing screen — mascot, title and primary CTA.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bestScore = 0;
  int _currentPhase = 1;
  bool _consentChecked = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowConsent());
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    setState(() {
      _bestScore = prefs.getInt(_bestScoreKey) ?? 0;
      _currentPhase = prefs.getInt(_phaseKey) ?? 1;
    });
  }

  Future<void> _maybeShowConsent() async {
    if (_consentChecked) {
      return;
    }
    _consentChecked = true;
    await ConsentService.load();
    if (!mounted) {
      return;
    }
    await ConsentService.ensureConsent(context);
  }

  void _onPlay() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => GameplayScreen(initialPhase: _currentPhase),
      ),
    ).then((_) => _loadProgress());
  }

  void _openLevelSelect() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => LevelSelectScreen(currentPhase: _currentPhase),
      ),
    ).then((_) => _loadProgress());
  }

  void _openSettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
    );
  }

  void _openRemoveAds() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (BuildContext _) => const RemoveAdsScreen()),
    );
  }

  void _openLegal() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => const local_legal.LegalScreenWrapper(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: JungleBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext _, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          const SizedBox(height: 16),
                          _Hero(bestScore: _bestScore, phase: _currentPhase),
                          PrimaryButton(
                            label: 'JOGAR',
                            icon: Icons.play_arrow_rounded,
                            onPressed: _onPlay,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: <Widget>[
                              SecondaryButton(
                                label: 'Fases',
                                icon: Icons.grid_view_rounded,
                                onPressed: _openLevelSelect,
                              ),
                              SecondaryButton(
                                label: 'Ajustes',
                                icon: Icons.tune_rounded,
                                onPressed: _openSettings,
                              ),
                              SecondaryButton(
                                label: 'Sem Ads',
                                icon: Icons.shield_outlined,
                                onPressed: _openRemoveAds,
                              ),
                              SecondaryButton(
                                label: 'Legal',
                                icon: Icons.gavel_outlined,
                                onPressed: _openLegal,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.bestScore, required this.phase});

  final int bestScore;
  final int phase;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Image.asset(
          'assets/sprites/mascot_toucan.png',
          width: 150,
          height: 150,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Image.asset('assets/sprites/logo.png', width: 260),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: <Color>[Color(0x882DCE89), Color(0x44053D2A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.6),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.emoji_events_rounded,
                  color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Melhor: $bestScore',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(width: 18),
              const Icon(Icons.travel_explore_rounded,
                  color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Fase $phase',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
