import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import '../widgets/secondary_button.dart';

/// Celebrates a completed level with a large mascot, score recap and a
/// "next phase" CTA.
class LevelCompleteScreen extends StatefulWidget {
  const LevelCompleteScreen({required this.outcome, super.key});

  final LevelOutcome outcome;

  @override
  State<LevelCompleteScreen> createState() => _LevelCompleteScreenState();
}

class _LevelCompleteScreenState extends State<LevelCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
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
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          ScaleTransition(
                            scale: CurvedAnimation(
                              parent: _ctrl,
                              curve: Curves.elasticOut,
                            ),
                            child: Image.asset(
                              'assets/sprites/mascot_toucan.png',
                              width: 160,
                              height: 160,
                            ),
                          ),
                          Column(
                            children: <Widget>[
                              Text(
                                'FASE ${widget.outcome.phase} OK!',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.secondary,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '+${widget.outcome.score} pontos',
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
                                  AppColors.primary.withOpacity(0.45),
                                  AppColors.background.withOpacity(0.0),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: AppColors.primary.withOpacity(0.5),
                              ),
                            ),
                            child: const Text(
                              'Voce achou todas as palavras da selva.',
                              style: TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Column(
                            children: <Widget>[
                              PrimaryButton(
                                label: 'PROXIMA FASE',
                                icon: Icons.arrow_forward_rounded,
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
