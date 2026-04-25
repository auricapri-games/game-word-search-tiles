import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/core/placed_word.dart';

void main() {
  group('PlacedWord', () {
    const word = PlacedWord(
      text: 'SOL',
      row: 1,
      col: 1,
      dRow: 0,
      dCol: 1,
      found: false,
    );

    test('endRow / endCol are computed from length', () {
      expect(word.endRow, 1);
      expect(word.endCol, 3);
      expect(word.length, 3);
    });

    test('matchesPath accepts forward and reversed selections', () {
      expect(word.matchesPath(1, 1, 1, 3), isTrue);
      expect(word.matchesPath(1, 3, 1, 1), isTrue);
      expect(word.matchesPath(1, 1, 1, 4), isFalse);
    });

    test('copyWith mutates only the requested field', () {
      final found = word.copyWith(found: true);
      expect(found.found, isTrue);
      expect(found.text, word.text);
      expect(found.row, word.row);
    });

    test('equality and hash respect every field', () {
      const a = PlacedWord(
        text: 'SOL',
        row: 1,
        col: 1,
        dRow: 0,
        dCol: 1,
        found: false,
      );
      const b = PlacedWord(
        text: 'SOL',
        row: 1,
        col: 1,
        dRow: 0,
        dCol: 1,
        found: false,
      );
      const c = PlacedWord(
        text: 'SOL',
        row: 1,
        col: 1,
        dRow: 0,
        dCol: 1,
        found: true,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });
}
