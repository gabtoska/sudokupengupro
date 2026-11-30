import 'package:flutter/material.dart';
import '../logic/hint_engine.dart';
import '../models/app_settings.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'sudoku_cell_widget.dart';

/// The 9×9 board, drawn as a square of [size] logical pixels.
class SudokuGrid extends StatelessWidget {
  final GameState game;
  final AppSettings settings;
  final double size;
  final ValueChanged<int> onCellTap;

  const SudokuGrid({
    super.key,
    required this.game,
    required this.settings,
    required this.size,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    const inset = 5.0;
    final extent = (size - inset * 2 - 2) / 9;
    final selected = game.selectedIndex;
    final cells = game.puzzle.cells;
    final focusDigit = (settings.digitFirst ? game.activeDigit : null) ??
        (selected == null ? null : cells[selected].value);
    final peers = selected != null && settings.highlightPeers
        ? HintEngine.peersOf(selected)
        : const <int>{};
    final related = game.hint?.related ?? const <int>{};

    Widget cell(int i) {
      final origin = selected ?? 40;
      return SudokuCellWidget(
        cell: cells[i],
        extent: extent,
        isSelected: i == selected,
        isPeer: peers.contains(i),
        isSameNumber: settings.highlightSameNumbers &&
            focusDigit != null &&
            cells[i].value == focusDigit,
        isRelated: related.contains(i),
        isInvalid: game.invalidCells.contains(i),
        focusDigit: focusDigit,
        celebrateTick:
            game.completedCells.contains(i) ? game.completionTick : 0,
        celebrateDelay:
            (i ~/ 9 - origin ~/ 9).abs() + (i % 9 - origin % 9).abs(),
        onTap: () => onCellTap(i),
      );
    }

    return Semantics(
      container: true,
      label: 'Sudoku board',
      explicitChildNodes: true,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(inset),
        decoration: BoxDecoration(
          color: AppTheme.gridBackground(brightness),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppTheme.gridThickDivider(brightness)),
          boxShadow: AppShadows.card(brightness),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Stack(
            children: [
              Column(
                children: [
                  for (var r = 0; r < 9; r++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var c = 0; c < 9; c++)
                            Expanded(child: cell(r * 9 + c)),
                        ],
                      ),
                    ),
                ],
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
    final cell = size.width / 9;
    // Thin lines first so thick ones always cross over them.
    for (final isThick in [false, true]) {
      final paint = Paint()
        ..color = isThick ? thick : thin
        ..strokeWidth = isThick ? 2 : 1;
      for (var i = 1; i < 9; i++) {
        if ((i % 3 == 0) != isThick) continue;
        canvas.drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), paint);
        canvas.drawLine(Offset(0, i * cell), Offset(size.width, i * cell), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridLinesPainter old) =>
      thin != old.thin || thick != old.thick;
}
