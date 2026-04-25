import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/config/level_params.dart';

void main() {
  group('WordSearchParams.fromPhase', () {
    test('phase 1 baseline', () {
      final p = WordSearchParams.fromPhase(1);
      expect(p.gridSize, 8);
      expect(p.numWords, 4);
      expect(p.allowDiagonal, isFalse);
      expect(p.allowReverse, isFalse);
    });

    test('phase 5 unlocks diagonals', () {
      final p = WordSearchParams.fromPhase(5);
      expect(p.allowDiagonal, isTrue);
      expect(p.allowReverse, isFalse);
    });

    test('phase 10 unlocks reverse and is harder', () {
      final p = WordSearchParams.fromPhase(10);
      expect(p.allowDiagonal, isTrue);
      expect(p.allowReverse, isTrue);
      expect(p.maxAttempts, lessThan(10));
      expect(p.numWords, greaterThanOrEqualTo(7));
    });

    test('equality holds for same inputs', () {
      final a = WordSearchParams.fromPhase(7);
      final b = WordSearchParams.fromPhase(7);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('phase clamp protects against zero or negative', () {
      final p = WordSearchParams.fromPhase(0);
      expect(p.phase, 1);
    });
  });
}
