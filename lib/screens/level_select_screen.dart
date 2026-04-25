import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import 'gameplay_screen.dart';

/// Grid of phases — every phase is reachable since the game is procedural.
/// Phases above the player's progress are dim but still tappable so the
/// player can preview difficulty.
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({required this.currentPhase, super.key});

  final int currentPhase;

  static const int _maxShown = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolher fase'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text,
      ),
      extendBodyBehindAppBar: true,
      body: JungleBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GridView.builder(
              padding: const EdgeInsets.only(top: 8),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: _maxShown,
              itemBuilder: (BuildContext _, int idx) {
                final phase = idx + 1;
                final unlocked = phase <= currentPhase;
                return _PhaseTile(
                  phase: phase,
                  unlocked: unlocked,
                  onTap: () {
                    Navigator.of(context).pushReplacement<void, void>(
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) =>
                            GameplayScreen(initialPhase: phase),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseTile extends StatelessWidget {
  const _PhaseTile({
    required this.phase,
    required this.unlocked,
    required this.onTap,
  });

  final int phase;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: unlocked
                ? const LinearGradient(
                    colors: <Color>[Color(0xFFFFFCE6), AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: <Color>[
                      AppColors.backgroundAlt.withOpacity(0.7),
                      AppColors.background.withOpacity(0.5),
                    ],
                  ),
            border: Border.all(
              color: unlocked
                  ? const Color(0xFF7A5A1E)
                  : AppColors.primary.withOpacity(0.4),
              width: 1.4,
            ),
            boxShadow: unlocked
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 6,
                      offset: Offset(0, 4),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                unlocked ? Icons.travel_explore_rounded : Icons.lock_outline,
                color: unlocked ? AppColors.background : AppColors.text,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                '$phase',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  color: unlocked ? AppColors.background : AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
