import 'dart:math' as math;

import '../theme/app_tokens.dart';
import '../widgets/action_buttons.dart';
import '../widgets/number_pad.dart';

/// Sizes for every part of the game screen, computed from the space available
/// so the board and all controls are always on screen together.
class GameLayout {
  /// Controls beside the board instead of below it.
  final bool sideBySide;
  final double board;
  final double panelWidth;
  final double statusHeight;
  final bool showLabels;
  final int padColumns;
  final double keyHeight;
  final double gap;

  const GameLayout._({
    required this.sideBySide,
    required this.board,
    required this.panelWidth,
    required this.statusHeight,
    required this.showLabels,
    required this.padColumns,
    required this.keyHeight,
    required this.gap,
  });

  double get actionsHeight => ActionButtons.heightFor(showLabels: showLabels);
  double get padHeight => NumberPad.heightFor(padColumns, keyHeight);

  /// Height of everything except the board.
  double get controlsHeight => statusHeight + actionsHeight + padHeight + gap * 2;

  factory GameLayout.fit(double width, double height) {
    return width > height * 1.1 && width >= 480
        ? GameLayout._wide(width, height)
        : GameLayout._tall(width, height);
  }

  factory GameLayout._wide(double width, double height) {
    const gap = AppSpacing.lg;
    final panel = (width * 0.36).clamp(230.0, 380.0);
    final board = math.min(math.min(height, width - panel - gap), 820.0);
    final roomy = height >= 420;
    final status = height >= 540 ? 132.0 : (roomy ? 72.0 : 56.0);
    final inner = roomy ? AppSpacing.sm : AppSpacing.xs;
    final actions = ActionButtons.heightFor(showLabels: roomy);
    final room = height - status - actions - inner * 2;
    final three = (room - NumberPad.gap * 2) / 3;
    return GameLayout._(
      sideBySide: true,
      board: board,
      panelWidth: panel,
      statusHeight: status,
      showLabels: roomy,
      padColumns: three >= 36 ? 3 : 5,
      keyHeight: three >= 36
          ? math.min(three, 76)
          : ((room - NumberPad.gap) / 2).clamp(28.0, 60.0),
      gap: inner,
    );
  }

  factory GameLayout._tall(double width, double height) {
    // Roomiest first; the first arrangement that leaves the board large enough
    // wins, otherwise the one that keeps the board largest. Keys stay at least
    // 44px tall and wide.
    final enough = width < 560 ? width * 0.97 : width * 0.82;
    GameLayout? best;
    for (final (cols, key, status, labels, gap) in [
      (3, 60.0, 112.0, true, 14.0),
      (3, 52.0, 112.0, true, 12.0),
      (width >= 560 ? 9 : 5, 60.0, 112.0, true, 12.0),
      (5, 52.0, 88.0, true, 10.0),
      (5, 48.0, 64.0, false, 8.0),
      (5, 44.0, 52.0, false, 6.0),
    ]) {
      final fixed = status +
          ActionButtons.heightFor(showLabels: labels) +
          NumberPad.heightFor(cols, key) +
          gap * 3;
      final board = math.max(120.0, math.min(width, height - fixed));
      if (best != null && board <= best.board) continue;
      best = GameLayout._(
        sideBySide: false,
        board: board,
        panelWidth: math.min(width, math.max(board, 420)),
        statusHeight: status,
        showLabels: labels,
        padColumns: cols,
        keyHeight: key,
        gap: gap,
      );
      if (board >= enough) break;
    }
    return best!;
  }
}
