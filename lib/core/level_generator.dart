import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';
import 'placed_word.dart';
import 'word_dictionary.dart';

/// Generates a 100% solvable Caca Palavras board by construction.
///
/// Algorithm:
///  1. Pick N candidate words from the pool, sorted longest-first.
///  2. For each word, try random (row, col, direction) placements until
///     one fits without conflicting with previously-placed letters.
///     If 200 retries fail, the word is dropped (cannot fit).
///  3. Fill remaining cells with random uppercase A-Z.
///
/// Solvability: any word that ended up on the board exists at known
/// (row, col, dRow, dCol). The rules engine matches those coordinates.
class WordSearchGenerator
    extends LevelGenerator<WordSearchParams, WordSearchState> {
  const WordSearchGenerator();

  @override
  WordSearchState generate(WordSearchParams params) {
    final rng = SeededRandom(params.seed);

    final words = _pickWords(rng, params);
    final size = params.gridSize;
    final grid = List<String?>.filled(size * size, null);
    final placed = <PlacedWord>[];

    final directions = <List<int>>[
      <int>[0, 1],
      <int>[1, 0],
    ];
    if (params.allowDiagonal) {
      directions.add(<int>[1, 1]);
      directions.add(<int>[-1, 1]);
    }
    if (params.allowReverse) {
      directions.add(<int>[0, -1]);
      directions.add(<int>[-1, 0]);
      if (params.allowDiagonal) {
        directions.add(<int>[-1, -1]);
        directions.add(<int>[1, -1]);
      }
    }

    for (final word in words) {
      var attempts = 0;
      var placedOk = false;
      while (attempts < 200 && !placedOk) {
        attempts++;
        final dir = directions[rng.nextInt(directions.length)];
        final dr = dir[0];
        final dc = dir[1];
        final rowMin = dr >= 0 ? 0 : (word.length - 1);
        final rowMax = dr <= 0 ? size - 1 : size - word.length;
        final colMin = dc >= 0 ? 0 : (word.length - 1);
        final colMax = dc <= 0 ? size - 1 : size - word.length;
        if (rowMin > rowMax || colMin > colMax) {
          continue;
        }
        final r0 = rowMin + rng.nextInt(rowMax - rowMin + 1);
        final c0 = colMin + rng.nextInt(colMax - colMin + 1);
        if (_tryPlace(grid, size, word, r0, c0, dr, dc)) {
          placed.add(PlacedWord(
            text: word,
            row: r0,
            col: c0,
            dRow: dr,
            dCol: dc,
            found: false,
          ));
          placedOk = true;
        }
      }
      // If a word can't be placed in 200 tries, skip it. Generator returns
      // whatever fit. params.numWords is therefore an upper bound.
    }

    // Fill blanks with random uppercase letters.
    for (var i = 0; i < grid.length; i++) {
      if (grid[i] == null) {
        grid[i] = String.fromCharCode(65 + rng.nextInt(26));
      }
    }

    final letters = grid.map<String>((String? v) => v ?? '?').toList(
          growable: false,
        );

    return WordSearchState(
      phase: params.phase,
      score: 0,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      gridSize: size,
      letters: letters,
      words: List<PlacedWord>.unmodifiable(placed),
      lastFoundIndex: -1,
      maxAttempts: params.maxAttempts,
    );
  }

  bool _tryPlace(
    List<String?> grid,
    int size,
    String word,
    int row,
    int col,
    int dRow,
    int dCol,
  ) {
    for (var i = 0; i < word.length; i++) {
      final r = row + dRow * i;
      final c = col + dCol * i;
      if (r < 0 || r >= size || c < 0 || c >= size) {
        return false;
      }
      final existing = grid[r * size + c];
      if (existing != null && existing != word[i]) {
        return false;
      }
    }
    for (var i = 0; i < word.length; i++) {
      final r = row + dRow * i;
      final c = col + dCol * i;
      grid[r * size + c] = word[i];
    }
    return true;
  }

  List<String> _pickWords(SeededRandom rng, WordSearchParams params) {
    final eligible = kTropicalWordPool
        .where((String w) =>
            w.length >= params.minWordLength &&
            w.length <= params.maxWordLength)
        .toList();
    // Shuffle deterministically using rng.
    for (var i = eligible.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = eligible[i];
      eligible[i] = eligible[j];
      eligible[j] = tmp;
    }
    final picked = eligible.take(params.numWords).toList()
      ..sort((String a, String b) => b.length.compareTo(a.length));
    return picked;
  }

  @override
  bool validateSolvable(WordSearchState state) {
    final size = state.gridSize;
    for (final word in state.words) {
      for (var i = 0; i < word.length; i++) {
        final r = word.row + word.dRow * i;
        final c = word.col + word.dCol * i;
        if (r < 0 || r >= size || c < 0 || c >= size) {
          return false;
        }
        if (state.letterAt(r, c) != word.text[i]) {
          return false;
        }
      }
    }
    return state.words.isNotEmpty;
  }
}
