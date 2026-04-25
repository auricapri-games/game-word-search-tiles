import 'package:auricapri_engine/auricapri_engine.dart';

/// Per-phase parameters for Caca Palavras.
///
/// Difficulty curve:
/// - phase 1..2:   4 words, 8x8, no diagonals/back, max 8 attempts
/// - phase 3..5:   5 words, diagonals, max 7 attempts
/// - phase 6..9:   6 words, diagonals + reverse, max 6 attempts
/// - phase 10+:    7-8 words, all directions, fewer attempts
class WordSearchParams extends LevelParams {
  const WordSearchParams({
    required super.phase,
    required super.seed,
    required this.gridSize,
    required this.numWords,
    required this.allowDiagonal,
    required this.allowReverse,
    required this.maxAttempts,
    required this.minWordLength,
    required this.maxWordLength,
  });

  final int gridSize;
  final int numWords;
  final bool allowDiagonal;
  final bool allowReverse;
  final int maxAttempts;
  final int minWordLength;
  final int maxWordLength;

  factory WordSearchParams.fromPhase(int phase, {int? seed}) {
    final p = phase < 1 ? 1 : phase;
    final actualSeed = seed ?? p;

    final numWords = (4 + (p - 1) ~/ 2).clamp(4, 8);
    final allowDiagonal = p >= 3;
    final allowReverse = p >= 6;
    final maxAttempts = (10 - (p - 1) ~/ 2).clamp(5, 10);
    final maxWordLength = (4 + (p - 1) ~/ 3).clamp(4, 7);

    return WordSearchParams(
      phase: p,
      seed: actualSeed,
      gridSize: 8,
      numWords: numWords,
      allowDiagonal: allowDiagonal,
      allowReverse: allowReverse,
      maxAttempts: maxAttempts,
      minWordLength: 3,
      maxWordLength: maxWordLength,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WordSearchParams &&
      other.phase == phase &&
      other.seed == seed &&
      other.gridSize == gridSize &&
      other.numWords == numWords &&
      other.allowDiagonal == allowDiagonal &&
      other.allowReverse == allowReverse &&
      other.maxAttempts == maxAttempts &&
      other.minWordLength == minWordLength &&
      other.maxWordLength == maxWordLength;

  @override
  int get hashCode => Object.hash(
        phase,
        seed,
        gridSize,
        numWords,
        allowDiagonal,
        allowReverse,
        maxAttempts,
        minWordLength,
        maxWordLength,
      );
}
