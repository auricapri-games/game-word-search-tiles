import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import '../widgets/secondary_button.dart';

/// Lost-the-level state — friendly mascot, recap, and a retry CTA.
class GameOverScreen extends StatelessWidget {
  const GameOverScreen({required this.outcome, super.key});

  final LevelOutcome outcome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: JungleBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext _, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          Image.asset(
                            'assets/sprites/mascot_toucan.png',
                            width: 150,
                            height: 150,
                          ),
                          Column(
                            children: <Widget>[
                              const Text(
                                'PERDEU A SELVA',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.accent,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pontos: ${outcome.score}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: AppColors.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: <Color>[
                                  AppColors.accent.withOpacity(0.35),
                                  AppColors.background.withOpacity(0.0),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: AppColors.accent.withOpacity(0.5),
                              ),
                            ),
                            child: const Text(
                              'Acabaram as tentativas — bora tentar de novo, '
                              'a selva nao desiste de voce.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Column(
                            children: <Widget>[
                              PrimaryButton(
                                label: 'TENTAR DE NOVO',
                                icon: Icons.refresh_rounded,
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                              ),
                              const SizedBox(height: 10),
                              SecondaryButton(
                                label: 'Voltar',
                                icon: Icons.home_rounded,
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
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
