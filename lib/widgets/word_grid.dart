import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Pure-presentation grid of letter tiles. Receives a flat list of letters,
/// the gridSize, the currently-selected path, and the set of cells that
/// belong to already-found words. Emits high-level pointer callbacks
/// (start / update / end), letting the parent screen translate them into
/// `SelectionMove`s and feed the rules engine.
class WordGrid extends StatelessWidget {
  const WordGrid({
    required this.gridSize,
    required this.letters,
    required this.selectedPath,
    required this.foundCells,
    required this.justFoundCells,
    required this.onCellPanStart,
    required this.onCellPanUpdate,
    required this.onPanEnd,
    super.key,
  });

  final int gridSize;
  final List<String> letters;
  final List<int> selectedPath;
  final Set<int> foundCells;
  final Set<int> justFoundCells;
  final void Function(int row, int col) onCellPanStart;
  final void Function(int row, int col) onCellPanUpdate;
  final VoidCallback onPanEnd;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (BuildContext _, BoxConstraints c) {
          final size = c.biggest.shortestSide;
          final cell = size / gridSize;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (DragStartDetails d) {
              final pos = d.localPosition;
              final row = (pos.dy / cell).floor().clamp(0, gridSize - 1);
              final col = (pos.dx / cell).floor().clamp(0, gridSize - 1);
              onCellPanStart(row, col);
            },
            onPanUpdate: (DragUpdateDetails d) {
              final pos = d.localPosition;
              final row = (pos.dy / cell).floor().clamp(0, gridSize - 1);
              final col = (pos.dx / cell).floor().clamp(0, gridSize - 1);
              onCellPanUpdate(row, col);
            },
            onPanEnd: (DragEndDetails _) => onPanEnd(),
            onPanCancel: onPanEnd,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: <Color>[
                    Color(0xFF0A6E47),
                    Color(0xFF053D2A),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.55),
                  width: 1.6,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridSize,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: gridSize * gridSize,
                itemBuilder: (BuildContext _, int idx) {
                  final letter = letters[idx];
                  final isSelected = selectedPath.contains(idx);
                  final isFound = foundCells.contains(idx);
                  final isJustFound = justFoundCells.contains(idx);
                  return _LetterTile(
                    letter: letter,
                    selected: isSelected,
                    found: isFound,
                    flash: isJustFound,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.selected,
    required this.found,
    required this.flash,
  });

  final String letter;
  final bool selected;
  final bool found;
  final bool flash;

  @override
  Widget build(BuildContext context) {
    final Color faceTop;
    final Color faceBottom;
    final Color border;
    final Color glow;
    final Color textColor;
    if (flash) {
      faceTop = const Color(0xFFFFE6A0);
      faceBottom = AppColors.secondary;
      border = AppColors.secondary;
      glow = AppColors.secondary;
      textColor = AppColors.background;
    } else if (selected) {
      faceTop = const Color(0xFF8AF5BE);
      faceBottom = AppColors.primary;
      border = Colors.white;
      glow = AppColors.primary;
      textColor = AppColors.background;
    } else if (found) {
      faceTop = const Color(0xFF1E5C42);
      faceBottom = const Color(0xFF0E3826);
      border = AppColors.primary.withOpacity(0.6);
      glow = AppColors.primary.withOpacity(0.0);
      textColor = const Color(0xFFA9DFBF);
    } else {
      faceTop = const Color(0xFFFFFCE6);
      faceBottom = AppColors.secondary;
      border = const Color(0xFF7A5A1E);
      glow = Colors.transparent;
      textColor = AppColors.background;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: <Color>[faceTop, faceBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: border, width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: glow.withOpacity(glow == Colors.transparent ? 0 : 0.55),
            blurRadius: 10,
            spreadRadius: 1,
          ),
          const BoxShadow(
            color: Color(0x66000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Text(
            letter,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 24,
              color: textColor,
              shadows: const <Shadow>[
                Shadow(
                  color: Color(0x55000000),
                  offset: Offset(0, 1),
                  blurRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
