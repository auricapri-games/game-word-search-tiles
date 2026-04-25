// Integration test — boots the real app, drives the rules engine through
// a full level, and proves wrong guesses do NOT auto-clear the board.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/config/level_params.dart';
import 'package:game_word_search_tiles/core/game_rules.dart';
import 'package:game_word_search_tiles/core/level_generator.dart';
import 'package:game_word_search_tiles/core/selection_move.dart';
import 'package:game_word_search_tiles/main.dart';
import 'package:game_word_search_tiles/screens/gameplay_screen.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots and reaches the home screen with PLAY CTA',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GameWordSearchTilesApp());
    // Splash auto-navigates after ~1.7s; pump until the splash timer fires
    // and the new route settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();

    expect(find.text('JOGAR'), findsWidgets);
  });

  testWidgets('gameplay generator + rules complete a level end-to-end',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: GameplayScreen(initialPhase: 1),
    ));
    await tester.pump(const Duration(milliseconds: 50));

    const rules = WordSearchRules();
    final params = WordSearchParams.fromPhase(1);
    final state = const WordSearchGenerator().generate(params);
    expect(state.gridSize, 8);
    expect(state.letters.length, 64);
    expect(state.words.isNotEmpty, true);

    var current = state;
    for (final word in state.words) {
      current = rules.applyMove(
        current,
        SelectionMove(
          startRow: word.row,
          startCol: word.col,
          endRow: word.endRow,
          endCol: word.endCol,
        ),
      );
    }
    expect(current.isWon, true);
    expect(current.score > 0, true);
  });

  testWidgets('wrong selections never auto-clear the board',
      (WidgetTester tester) async {
    final params = WordSearchParams.fromPhase(1);
    final state = const WordSearchGenerator().generate(params);
    const rules = WordSearchRules();
    var s = state;
    const attempts = <SelectionMove>[
      SelectionMove(startRow: 0, startCol: 0, endRow: 0, endCol: 0),
      SelectionMove(startRow: 1, startCol: 2, endRow: 1, endCol: 2),
      SelectionMove(startRow: 7, startCol: 7, endRow: 7, endCol: 7),
    ];
    for (final m in attempts) {
      s = rules.applyMove(s, m);
    }
    expect(s.isWon, false);
    expect(s.foundCount, 0);
  });
}
