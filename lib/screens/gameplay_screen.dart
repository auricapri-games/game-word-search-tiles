import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/level_params.dart';
import '../core/game_rules.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';
import '../core/selection_move.dart';
import '../ds/app_colors.dart';
import '../widgets/jungle_background.dart';
import '../widgets/score_card.dart';
import '../widgets/word_grid.dart';
import '../widgets/word_list.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

const String _bestScoreKey = 'word_search_best_score';
const String _phaseKey = 'word_search_phase';

/// Stateful gameplay screen. Holds [WordSearchState] in a ValueNotifier,
/// translates pointer drags into [SelectionMove]s and feeds them to the
/// rules engine. No setState in the gameplay code path — UI rebuilds via
/// ValueListenableBuilder.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({required this.initialPhase, super.key});

  final int initialPhase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  static const WordSearchGenerator _generator = WordSearchGenerator();
  static const WordSearchRules _rules = WordSearchRules();

  late ValueNotifier<WordSearchState> _state;
  final ValueNotifier<List<int>> _selectedPath = ValueNotifier<List<int>>(
    const <int>[],
  );
  final ValueNotifier<Set<int>> _justFoundCells = ValueNotifier<Set<int>>(
    const <int>{},
  );
  bool _hasInteracted = false;
  bool _completionDispatched = false;

  @override
  void initState() {
    super.initState();
    final params = WordSearchParams.fromPhase(widget.initialPhase);
    _state = ValueNotifier<WordSearchState>(_generator.generate(params));
  }

  @override
  void dispose() {
    _state.dispose();
    _selectedPath.dispose();
    _justFoundCells.dispose();
    super.dispose();
  }

  void _onCellPanStart(int row, int col) {
    if (_state.value.isOver) {
      return;
    }
    _hasInteracted = true;
    final idx = row * _state.value.gridSize + col;
    _selectedPath.value = <int>[idx];
  }

  void _onCellPanUpdate(int row, int col) {
    if (_state.value.isOver) {
      return;
    }
    if (_selectedPath.value.isEmpty) {
      return;
    }
    final size = _state.value.gridSize;
    final start = _selectedPath.value.first;
    final r0 = start ~/ size;
    final c0 = start % size;
    if (r0 == row && c0 == col) {
      _selectedPath.value = <int>[start];
      return;
    }
    final dr = row - r0;
    final dc = col - c0;
    final isStraight = dr == 0 || dc == 0 || dr.abs() == dc.abs();
    final snappedRow = !isStraight && dr.abs() <= dc.abs() ? r0 : row;
    final snappedCol = !isStraight && dr.abs() > dc.abs() ? c0 : col;
    final dr2 = snappedRow - r0;
    final dc2 = snappedCol - c0;
    final stepRow = dr2 == 0 ? 0 : (dr2 > 0 ? 1 : -1);
    final stepCol = dc2 == 0 ? 0 : (dc2 > 0 ? 1 : -1);
    final length = (dr2.abs() > dc2.abs() ? dr2.abs() : dc2.abs()) + 1;
    final path = <int>[
      for (int i = 0; i < length; i++)
        (r0 + stepRow * i) * size + (c0 + stepCol * i),
    ];
    _selectedPath.value = path;
  }

  void _onPanEnd() {
    final path = _selectedPath.value;
    _selectedPath.value = const <int>[];
    if (path.length < 2) {
      return;
    }
    final size = _state.value.gridSize;
    final start = path.first;
    final end = path.last;
    final move = SelectionMove(
      startRow: start ~/ size,
      startCol: start % size,
      endRow: end ~/ size,
      endCol: end % size,
    );
    final next = _rules.applyMove(_state.value, move);
    _state.value = next;
    if (next.lastFoundIndex >= 0) {
      _flashFoundCells(next, next.lastFoundIndex);
    }
    if (next.isOver) {
      _saveProgressAndExit(next);
    }
  }

  Future<void> _flashFoundCells(WordSearchState s, int idx) async {
    final word = s.words[idx];
    final cells = <int>{};
    for (var i = 0; i < word.length; i++) {
      cells.add(
        (word.row + word.dRow * i) * s.gridSize + (word.col + word.dCol * i),
      );
    }
    _justFoundCells.value = cells;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _justFoundCells.value = const <int>{};
  }

  Future<void> _saveProgressAndExit(WordSearchState s) async {
    if (_completionDispatched) {
      return;
    }
    _completionDispatched = true;
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt(_bestScoreKey) ?? 0;
    if (s.score > best) {
      await prefs.setInt(_bestScoreKey, s.score);
    }
    if (s.isWon) {
      await prefs.setInt(_phaseKey, s.phase + 1);
    }
    if (!mounted) {
      return;
    }
    final outcome = LevelOutcome(
      phase: s.phase,
      won: s.isWon,
      score: s.score,
      movesUsed: s.movesUsed,
      timeMs: 0,
    );
    final next = await Navigator.of(context).pushReplacement<bool, void>(
      MaterialPageRoute<bool>(
        builder: (BuildContext _) => s.isWon
            ? LevelCompleteScreen(outcome: outcome)
            : GameOverScreen(outcome: outcome),
      ),
    );
    if (!mounted) {
      return;
    }
    if (next ?? false) {
      _completionDispatched = false;
      _hasInteracted = false;
      final phase = s.isWon ? s.phase + 1 : s.phase;
      _state.value = _generator.generate(WordSearchParams.fromPhase(phase));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: JungleBackground(
        child: SafeArea(
          child: ValueListenableBuilder<WordSearchState>(
            valueListenable: _state,
            builder: (BuildContext _, WordSearchState s, Widget? __) {
              final foundCells = <int>{};
              final wordTexts = <String>[];
              final foundFlags = <bool>[];
              for (final word in s.words) {
                wordTexts.add(word.text);
                foundFlags.add(word.found);
                if (word.found) {
                  for (var i = 0; i < word.length; i++) {
                    foundCells.add(
                      (word.row + word.dRow * i) * s.gridSize +
                          (word.col + word.dCol * i),
                    );
                  }
                }
              }
              return Column(
                children: <Widget>[
                  _GameHud(state: s),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: WordList(
                      words: wordTexts,
                      foundFlags: foundFlags,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: ValueListenableBuilder<List<int>>(
                          valueListenable: _selectedPath,
                          builder: (BuildContext _, List<int> path, Widget? __) {
                            return ValueListenableBuilder<Set<int>>(
                              valueListenable: _justFoundCells,
                              builder: (BuildContext _, Set<int> flash,
                                  Widget? __) {
                                return WordGrid(
                                  gridSize: s.gridSize,
                                  letters: s.letters,
                                  selectedPath: path,
                                  foundCells: foundCells,
                                  justFoundCells: flash,
                                  onCellPanStart: _onCellPanStart,
                                  onCellPanUpdate: _onCellPanUpdate,
                                  onPanEnd: _onPanEnd,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: _hasInteracted ? 0.0 : 1.0,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.black.withOpacity(0.35),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.4),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(Icons.touch_app_rounded,
                                color: AppColors.secondary, size: 18),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Arraste por cima das letras para formar uma palavra.',
                                style: TextStyle(
                                  color: AppColors.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GameHud extends StatelessWidget {
  const _GameHud({required this.state});

  final WordSearchState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Row(
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerHigh.withOpacity(0.6),
                  border: Border.all(color: cs.primary.withOpacity(0.4)),
                ),
                child: Icon(Icons.arrow_back_rounded,
                    color: cs.onSurface, size: 18),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ScoreCard(
            label: 'PONTOS',
            value: '${state.score}',
            icon: Icons.star_rounded,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: ScoreCard(
                label: 'FASE ${state.phase}',
                value: '${state.foundCount}/${state.words.length}',
                icon: Icons.check_circle_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
