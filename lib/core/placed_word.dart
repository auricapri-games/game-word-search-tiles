import 'package:meta/meta.dart';

/// A word placed on the board with its origin, direction and found flag.
@immutable
class PlacedWord {
  const PlacedWord({
    required this.text,
    required this.row,
    required this.col,
    required this.dRow,
    required this.dCol,
    required this.found,
  });

  final String text;
  final int row;
  final int col;
  final int dRow;
  final int dCol;
  final bool found;

  int get length => text.length;

  int get endRow => row + dRow * (length - 1);
  int get endCol => col + dCol * (length - 1);

  PlacedWord copyWith({bool? found}) => PlacedWord(
        text: text,
        row: row,
        col: col,
        dRow: dRow,
        dCol: dCol,
        found: found ?? this.found,
      );

  /// True if the segment (r1,c1) -> (r2,c2) (inclusive) matches this
  /// word's path in either direction.
  bool matchesPath(int r1, int c1, int r2, int c2) {
    final headForward = row == r1 && col == c1 && endRow == r2 && endCol == c2;
    final headReversed = row == r2 && col == c2 && endRow == r1 && endCol == c1;
    return headForward || headReversed;
  }

  @override
  bool operator ==(Object other) =>
      other is PlacedWord &&
      other.text == text &&
      other.row == row &&
      other.col == col &&
      other.dRow == dRow &&
      other.dCol == dCol &&
      other.found == found;

  @override
  int get hashCode => Object.hash(text, row, col, dRow, dCol, found);
}
