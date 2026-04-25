import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

import 'placed_word.dart';

/// Immutable snapshot of a Caca Palavras board.
@immutable
class WordSearchState extends GameState {
  const WordSearchState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.gridSize,
    required this.letters,
    required this.words,
    required this.lastFoundIndex,
    required this.maxAttempts,
  });

  /// Square grid side. Letters are stored row-major in [letters].
  final int gridSize;

  /// Flat row-major letter grid (length == gridSize * gridSize).
  final List<String> letters;

  /// Words placed on the board. Found ones have [PlacedWord.found] = true.
  final List<PlacedWord> words;

  /// Index of the most-recently-found word in [words], or -1.
  /// Used by the UI to flash the just-cleared word in green.
  final int lastFoundIndex;

  /// Max wrong selection attempts before the level is lost.
  final int maxAttempts;

  int get foundCount => words.where((PlacedWord w) => w.found).length;

  int get remainingCount => words.length - foundCount;

  int get attemptsRemaining => maxAttempts - movesUsed + foundCount;

  String letterAt(int row, int col) => letters[row * gridSize + col];

  WordSearchState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    int? gridSize,
    List<String>? letters,
    List<PlacedWord>? words,
    int? lastFoundIndex,
    int? maxAttempts,
  }) =>
      WordSearchState(
        phase: phase ?? this.phase,
        score: score ?? this.score,
        movesUsed: movesUsed ?? this.movesUsed,
        isOver: isOver ?? this.isOver,
        isWon: isWon ?? this.isWon,
        gridSize: gridSize ?? this.gridSize,
        letters: letters ?? this.letters,
        words: words ?? this.words,
        lastFoundIndex: lastFoundIndex ?? this.lastFoundIndex,
        maxAttempts: maxAttempts ?? this.maxAttempts,
      );
}
