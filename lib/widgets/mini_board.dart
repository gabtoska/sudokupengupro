import 'package:flutter/material.dart';

import '../models/sudoku_puzzle.dart';

/// A thumbnail of a board: filled cells as blocks, without readable digits.
class MiniBoard extends StatelessWidget {
  final SudokuPuzzle puzzle;
  final double size;
  final Color color;

  const MiniBoard({
    super.key,
    required this.puzzle,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: _MiniBoardPainter(puzzle, color),
        ),
      );
}

class _MiniBoardPainter extends CustomPainter {
  final SudokuPuzzle puzzle;
  final Color color;

  _MiniBoardPainter(this.puzzle, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const boxGap = 2.5;
    final cell = (size.width - boxGap * 2) / 9;
    for (final c in puzzle.cells) {
      final alpha = c.isGiven ? 0.5 : (c.value != null ? 1.0 : 0.14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c.col * cell + (c.col ~/ 3) * boxGap + 0.6,
            c.row * cell + (c.row ~/ 3) * boxGap + 0.6,
            cell - 1.2,
            cell - 1.2,
          ),
          const Radius.circular(1.6),
        ),
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_MiniBoardPainter old) =>
      old.puzzle != puzzle || old.color != color;
}
