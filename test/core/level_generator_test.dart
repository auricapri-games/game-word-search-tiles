import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/config/level_params.dart';
import 'package:game_word_search_tiles/core/level_generator.dart';

void main() {
  group('WordSearchGenerator', () {
    const generator = WordSearchGenerator();

    test('generates a board for phase 1 with words placed', () {
      final params = WordSearchParams.fromPhase(1);
      final state = generator.generate(params);
      expect(state.gridSize, 8);
      expect(state.letters.length, 64);
      expect(state.words.isNotEmpty, isTrue);
      expect(generator.validateSolvable(state), isTrue);
    });

    test('1000 seeds produce 100% solvable boards', () {
      var failures = 0;
      for (var seed = 1; seed <= 1000; seed++) {
        final params = WordSearchParams.fromPhase(
          1 + (seed % 12),
          seed: seed,
        );
        final state = generator.generate(params);
        if (!generator.validateSolvable(state)) {
          failures++;
        }
      }
      expect(failures, 0);
    });

    test('all placed words actually trace valid letters on the grid', () {
      final params = WordSearchParams.fromPhase(7);
      final state = generator.generate(params);
      for (final word in state.words) {
        var assembled = '';
        for (var i = 0; i < word.length; i++) {
          final r = word.row + word.dRow * i;
          final c = word.col + word.dCol * i;
          assembled += state.letterAt(r, c);
        }
        expect(assembled, word.text);
      }
    });

    test('phase 1 has only horizontal/vertical placements', () {
      final state =
          generator.generate(WordSearchParams.fromPhase(1));
      for (final word in state.words) {
        // dRow and dCol must include a 0 — no diagonals at phase 1.
        expect(word.dRow == 0 || word.dCol == 0, isTrue,
            reason: 'phase 1 should not place diagonals');
      }
    });

    test('phase 8 may use diagonals or reverse directions', () {
      final params = WordSearchParams.fromPhase(8, seed: 42);
      final state = generator.generate(params);
      expect(state.gridSize, 8);
      expect(state.words.length, greaterThanOrEqualTo(1));
    });
  });
}
