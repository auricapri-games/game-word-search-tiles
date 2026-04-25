import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/config/level_params.dart';
import 'package:game_word_search_tiles/core/game_rules.dart';
import 'package:game_word_search_tiles/core/level_generator.dart';
import 'package:game_word_search_tiles/core/selection_move.dart';

void main() {
  const rules = WordSearchRules();
  const generator = WordSearchGenerator();

  group('WordSearchRules', () {
    test('selecting an unfound word marks it found and increases score', () {
      final state = generator.generate(WordSearchParams.fromPhase(1, seed: 1));
      final firstWord = state.words.first;
      final move = SelectionMove(
        startRow: firstWord.row,
        startCol: firstWord.col,
        endRow: firstWord.endRow,
        endCol: firstWord.endCol,
      );
      final next = rules.applyMove(state, move);
      expect(next.words.first.found, isTrue);
      expect(next.score, greaterThan(state.score));
      expect(next.lastFoundIndex, 0);
    });

    test('selecting in reverse direction also matches the word', () {
      final state = generator.generate(WordSearchParams.fromPhase(1, seed: 3));
      final firstWord = state.words.first;
      final move = SelectionMove(
        startRow: firstWord.endRow,
        startCol: firstWord.endCol,
        endRow: firstWord.row,
        endCol: firstWord.col,
      );
      final next = rules.applyMove(state, move);
      expect(next.words.first.found, isTrue);
    });

    test('all words found triggers isWon', () {
      var s = generator.generate(WordSearchParams.fromPhase(1, seed: 9));
      for (final word in s.words) {
        s = rules.applyMove(
          s,
          SelectionMove(
            startRow: word.row,
            startCol: word.col,
            endRow: word.endRow,
            endCol: word.endCol,
          ),
        );
      }
      expect(s.isWon, isTrue);
      expect(s.isOver, isTrue);
    });

    test('exhausting wrong attempts triggers game over', () {
      final params = WordSearchParams.fromPhase(1, seed: 5);
      var s = generator.generate(params);
      // Single-cell selections are invalid (not a straight line of length>=2)
      // so use 2-cell mismatches instead.
      const wrong = SelectionMove(
        startRow: 0,
        startCol: 0,
        endRow: 0,
        endCol: 1,
      );
      var safety = 0;
      while (!s.isOver && safety < 50) {
        s = rules.applyMove(s, wrong);
        safety++;
      }
      expect(s.isOver, isTrue);
      expect(s.isWon, isFalse);
    });

    test('non-straight selections are rejected as illegal', () {
      final s = generator.generate(WordSearchParams.fromPhase(1, seed: 11));
      const knight = SelectionMove(
        startRow: 0,
        startCol: 0,
        endRow: 1,
        endCol: 2,
      );
      expect(rules.isLegal(s, knight), isFalse);
      final after = rules.applyMove(s, knight);
      expect(after.score, s.score);
      expect(after.movesUsed, s.movesUsed);
    });

    test('out-of-bounds selections are rejected', () {
      final s = generator.generate(WordSearchParams.fromPhase(1, seed: 13));
      const oob = SelectionMove(
        startRow: -1,
        startCol: 0,
        endRow: 0,
        endCol: 0,
      );
      expect(rules.isLegal(s, oob), isFalse);
    });
  });

  group('SelectionMove', () {
    test('horizontal line is straight', () {
      const m = SelectionMove(startRow: 0, startCol: 0, endRow: 0, endCol: 5);
      expect(m.isStraightLine, isTrue);
      expect(m.length, 6);
    });

    test('diagonal of 45 degrees is straight', () {
      const m = SelectionMove(startRow: 0, startCol: 0, endRow: 3, endCol: 3);
      expect(m.isStraightLine, isTrue);
      expect(m.length, 4);
    });

    test('knight move is not straight', () {
      const m = SelectionMove(startRow: 0, startCol: 0, endRow: 2, endCol: 1);
      expect(m.isStraightLine, isFalse);
    });

    test('zero-length is not straight', () {
      const m = SelectionMove(startRow: 1, startCol: 1, endRow: 1, endCol: 1);
      expect(m.isStraightLine, isFalse);
    });
  });
}
