import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'sudoku_cell_widget.dart';

class SudokuGrid extends StatelessWidget {
  final List<int?> cellValues;
  final List<bool> cellGiven;
  final List<Set<int>> cellNotes;
  final List<bool> cellErrors;
  final int? selectedIndex;
  final Set<int> peerIndices;
  final Set<int> sameNumberIndices;
  final Set<int> invalidIndices;
  final Set<int> completedIndices;
  final ValueChanged<int> onCellTap;

  const SudokuGrid({
    super.key,
    required this.cellValues,
    required this.cellGiven,
    required this.cellNotes,
    required this.cellErrors,
    this.selectedIndex,
    this.peerIndices = const {},
    this.sameNumberIndices = const {},
    this.invalidIndices = const {},
    this.completedIndices = const {},
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.gridBackground(brightness),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: brightness == Brightness.light
                  ? const Color(0xFF2E3440).withValues(alpha:0.06)
                  : Colors.black.withValues(alpha:0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // Grid background and cells
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 9,
                      childAspectRatio: 1,
                    ),
                    itemCount: 81,
                    itemBuilder: (context, index) {
                      return SudokuCellWidget(
                        index: index,
                        value: cellValues[index],
                        isGiven: cellGiven[index],
                        notes: cellNotes[index],
                        isError: cellErrors[index],
                        isSelected: selectedIndex == index,
                        isPeer: peerIndices.contains(index),
                        isSameNumber: sameNumberIndices.contains(index),
                        isInvalid: invalidIndices.contains(index),
                        isCompleted: completedIndices.contains(index),
                        onTap: () => onCellTap(index),
                      );
                    },
                  ),
                  // Grid lines overlay
                  CustomPaint(
                    size: Size.infinite,
                    painter: _GridLinesPainter(brightness: brightness),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GridLinesPainter extends CustomPainter {
  final Brightness brightness;

  _GridLinesPainter({required this.brightness});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 9;
    final thinPaint = Paint()
      ..color = AppTheme.gridThinDivider(brightness)
      ..strokeWidth = 1;
    final thickPaint = Paint()
      ..color = AppTheme.gridThickDivider(brightness)
      ..strokeWidth = 2.5;

    // Thin lines
    for (int i = 1; i < 9; i++) {
      if (i % 3 != 0) {
        canvas.drawLine(
          Offset(i * cellSize, 0),
          Offset(i * cellSize, size.height),
          thinPaint,
        );
        canvas.drawLine(
          Offset(0, i * cellSize),
          Offset(size.width, i * cellSize),
          thinPaint,
        );
      }
    }

    // Thick lines (box separators)
    for (int i = 3; i < 9; i += 3) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        thickPaint,
      );
      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        thickPaint,
      );
    }

    // Outer border
    final borderPaint = Paint()
      ..color = AppTheme.gridThickDivider(brightness)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GridLinesPainter oldDelegate) =>
      brightness != oldDelegate.brightness;
}
