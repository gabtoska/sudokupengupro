import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'sudoku_cell_widget.dart';

/// The 9×9 board. A softly shadowed, rounded surface with crisp box
/// separators painted above an animated cell grid.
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
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: AppTheme.gridBackground(brightness),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppTheme.border(brightness), width: 1),
          boxShadow: AppShadows.card(brightness),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Stack(
            children: [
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
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GridLinesPainter(
                      thin: AppTheme.gridThinDivider(brightness),
                      thick: AppTheme.gridThickDivider(brightness),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridLinesPainter extends CustomPainter {
  final Color thin;
  final Color thick;

  _GridLinesPainter({required this.thin, required this.thick});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 9;
    final thinPaint = Paint()
      ..color = thin
      ..strokeWidth = 1
      ..isAntiAlias = true;
    final thickPaint = Paint()
      ..color = thick
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 1; i < 9; i++) {
      final paint = i % 3 == 0 ? thickPaint : thinPaint;
      final d = i * cellSize;
      canvas.drawLine(Offset(d, 0), Offset(d, size.height), paint);
      canvas.drawLine(Offset(0, d), Offset(size.width, d), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridLinesPainter oldDelegate) =>
      thin != oldDelegate.thin || thick != oldDelegate.thick;
}
