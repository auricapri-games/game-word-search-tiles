import 'package:meta/meta.dart';

/// A player selection: a straight line on the grid from start to end.
/// Diagonals are allowed only if start/end form one of the 8 unit dirs.
@immutable
class SelectionMove {
  const SelectionMove({
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
  });

  final int startRow;
  final int startCol;
  final int endRow;
  final int endCol;

  int get dRowSign {
    final delta = endRow - startRow;
    if (delta == 0) {
      return 0;
    }
    return delta > 0 ? 1 : -1;
  }

  int get dColSign {
    final delta = endCol - startCol;
    if (delta == 0) {
      return 0;
    }
    return delta > 0 ? 1 : -1;
  }

  /// True if the move is a straight horizontal, vertical or 45-degree
  /// diagonal line (the 8 valid word-search directions, plus single-cell).
  bool get isStraightLine {
    if (startRow == endRow && startCol == endCol) {
      return false;
    }
    if (startRow == endRow || startCol == endCol) {
      return true;
    }
    return (endRow - startRow).abs() == (endCol - startCol).abs();
  }

  int get length {
    if (!isStraightLine) {
      return 0;
    }
    final rowSpan = (endRow - startRow).abs();
    final colSpan = (endCol - startCol).abs();
    return (rowSpan > colSpan ? rowSpan : colSpan) + 1;
  }
}
