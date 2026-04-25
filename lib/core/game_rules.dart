import 'package:auricapri_engine/auricapri_engine.dart';

import 'game_state.dart';
import 'placed_word.dart';
import 'selection_move.dart';

/// Pure rules engine. Given a state and a player selection, returns the
/// next state. Never mutates inputs, never performs IO.
class WordSearchRules
    extends GameRules<LevelParams, WordSearchState, SelectionMove> {
  const WordSearchRules();

  @override
  bool isLegal(WordSearchState state, SelectionMove move) {
    if (state.isOver) {
      return false;
    }
    if (!move.isStraightLine) {
      return false;
    }
    final size = state.gridSize;
    if (move.startRow < 0 || move.startRow >= size) {
      return false;
    }
    if (move.startCol < 0 || move.startCol >= size) {
      return false;
    }
    if (move.endRow < 0 || move.endRow >= size) {
      return false;
    }
    if (move.endCol < 0 || move.endCol >= size) {
      return false;
    }
    return true;
  }

  @override
  WordSearchState applyMove(WordSearchState state, SelectionMove move) {
    if (!isLegal(state, move)) {
      return state;
    }
    final foundIndex = _matchingWordIndex(state, move);
    if (foundIndex >= 0) {
      return _markFound(state, foundIndex);
    }
    return _registerMiss(state);
  }

  int _matchingWordIndex(WordSearchState state, SelectionMove move) {
    for (var i = 0; i < state.words.length; i++) {
      final word = state.words[i];
      if (word.found) {
        continue;
      }
      if (word.matchesPath(
        move.startRow,
        move.startCol,
        move.endRow,
        move.endCol,
      )) {
        return i;
      }
    }
    return -1;
  }

  WordSearchState _markFound(WordSearchState state, int index) {
    final updatedWords = List<PlacedWord>.of(state.words);
    final word = updatedWords[index];
    updatedWords[index] = word.copyWith(found: true);

    final allFound = updatedWords.every((PlacedWord w) => w.found);
    final pointsForWord = 10 * word.length;
    final newScore = state.score + pointsForWord;

    return state.copyWith(
      score: newScore,
      words: updatedWords,
      movesUsed: state.movesUsed + 1,
      lastFoundIndex: index,
      isOver: allFound,
      isWon: allFound,
    );
  }

  WordSearchState _registerMiss(WordSearchState state) {
    final newMoves = state.movesUsed + 1;
    final remainingTries = state.attemptsRemaining - 1;
    final isOut = remainingTries <= 0;
    return state.copyWith(
      movesUsed: newMoves,
      lastFoundIndex: -1,
      isOver: isOut,
      isWon: false,
    );
  }
}
