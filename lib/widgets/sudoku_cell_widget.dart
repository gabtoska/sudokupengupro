import 'package:flutter/material.dart';
import '../models/sudoku_cell.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';

/// A single board cell. All type scales with [extent], so the board stays
/// legible from a small phone to a desktop window.
class SudokuCellWidget extends StatefulWidget {
  final SudokuCell cell;
  final double extent;
  final bool isSelected;
  final bool isPeer;
  final bool isSameNumber;
  final bool isRelated;
  final bool isInvalid;

  /// Digit whose matching notes are emphasized.
  final int? focusDigit;

  /// Changes to a new non-zero value when this cell's unit was completed.
  final int celebrateTick;

  /// Stagger for the completion wave.
  final int celebrateDelay;
  final VoidCallback onTap;

  const SudokuCellWidget({
    super.key,
    required this.cell,
    required this.extent,
    required this.isSelected,
    required this.isPeer,
    required this.isSameNumber,
    required this.isRelated,
    required this.isInvalid,
    required this.focusDigit,
    required this.celebrateTick,
    required this.celebrateDelay,
    required this.onTap,
  });

  @override
  State<SudokuCellWidget> createState() => _SudokuCellWidgetState();
}

class _SudokuCellWidgetState extends State<SudokuCellWidget>
    with TickerProviderStateMixin {
  // Created in initState rather than lazily: a lazy controller first touched
  // in dispose() looks up the ticker on a dead element and throws.
  late final AnimationController _pop;
  late final AnimationController _wave;
  late final Animation<double> _popScale;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
        vsync: this, duration: AppDurations.cellPop, value: 1);
    _wave = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _popScale = Tween<double>(begin: 0.4, end: 1)
        .animate(CurvedAnimation(parent: _pop, curve: AppCurves.spring));
  }

  @override
  void didUpdateWidget(SudokuCellWidget old) {
    super.didUpdateWidget(old);
    if (reduceMotion(context)) return;
    if (old.cell.value != widget.cell.value && widget.cell.value != null) {
      _pop.forward(from: 0);
    }
    if (widget.celebrateTick != 0 &&
        old.celebrateTick != widget.celebrateTick) {
      _wave.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _wave.dispose();
    super.dispose();
  }

  /// 0→1→0 bump, offset per cell so completion ripples from the last move.
  double _bump(double t) {
    final start = 0.05 * widget.celebrateDelay;
    final local = ((t - start) / 0.4).clamp(0.0, 1.0);
    return Curves.easeOut.transform(local < 0.5 ? local * 2 : (1 - local) * 2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final board = BoardColors.get(context);
    final cell = widget.cell;
    final error = cell.isError || widget.isInvalid;

    final Color background;
    if (error) {
      background = AppTheme.errorCellColor(b);
    } else if (widget.isSelected) {
      background = board.selected;
    } else if (widget.isRelated) {
      background = board.related;
    } else if (widget.isSameNumber) {
      background = board.sameNumber;
    } else if (widget.isPeer) {
      background = board.peer;
    } else {
      background = AppTheme.surface(b);
    }

    return Semantics(
      label: _label(error),
      button: true,
      selected: widget.isSelected,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: reduceMotion(context) ? Duration.zero : AppDurations.fast,
            curve: AppCurves.smooth,
            decoration: BoxDecoration(
              color: background,
              border: widget.isSelected
                  ? Border.all(color: theme.colorScheme.primary, width: 2)
                  : null,
              borderRadius:
                  BorderRadius.circular(widget.isSelected ? AppRadius.xs : 0),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _wave,
                  builder: (context, child) {
                    final v = _wave.isAnimating ? _bump(_wave.value) : 0.0;
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        color:
                            theme.colorScheme.primary.withValues(alpha: 0.22 * v),
                      ),
                      child: Transform.scale(scale: 1 + 0.22 * v, child: child),
                    );
                  },
                  child: Center(child: _content(b, board, error)),
                ),
                // Errors are never shown by color alone.
                if (error)
                  Positioned(
                    right: widget.extent * 0.1,
                    top: widget.extent * 0.1,
                    child: Container(
                      width: widget.extent * 0.13,
                      height: widget.extent * 0.13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.errorNumberColor(b),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(Brightness b, BoardColors board, bool error) {
    final cell = widget.cell;
    if (cell.value != null) {
      return ScaleTransition(
        scale: _popScale,
        child: Text(
          '${cell.value}',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: widget.extent * 0.56,
            height: 1,
            fontWeight: cell.isGiven ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: -0.5,
            decoration: cell.isHint ? TextDecoration.underline : null,
            decorationStyle: TextDecorationStyle.dotted,
            color: error
                ? AppTheme.errorNumberColor(b)
                : cell.isGiven
                    ? AppTheme.givenNumberColor(b)
                    : board.userDigit,
          ),
        ),
      );
    }
    if (cell.notes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.all(widget.extent * 0.06),
      child: Column(
        children: [
          for (var r = 0; r < 3; r++)
            Expanded(
              child: Row(
                children: [
                  for (var n = r * 3 + 1; n <= r * 3 + 3; n++)
                    Expanded(
                      child: Center(
                        child: Text(
                          cell.notes.contains(n) ? '$n' : '',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: widget.extent * 0.25,
                            height: 1,
                            fontWeight: n == widget.focusDigit
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: n == widget.focusDigit
                                ? board.userDigit
                                : AppTheme.noteNumberColor(b),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _label(bool error) {
    final cell = widget.cell;
    final at = 'Row ${cell.row + 1}, column ${cell.col + 1}';
    if (cell.value != null) {
      final kind =
          cell.isGiven ? 'given' : (cell.isHint ? 'from a hint' : 'entered');
      return '$at, ${cell.value}, $kind${error ? ', incorrect' : ''}';
    }
    if (cell.notes.isNotEmpty) {
      return '$at, notes ${(cell.notes.toList()..sort()).join(', ')}';
    }
    return '$at, empty';
  }
}
