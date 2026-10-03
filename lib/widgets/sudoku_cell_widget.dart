import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// A single Sudoku cell with premium micro-animations:
///  • numbers spring in with a soft overshoot,
///  • highlight states cross-fade smoothly,
///  • the selected cell gets an accent ring,
///  • completing a row/column/box triggers a celebratory pulse.
class SudokuCellWidget extends StatefulWidget {
  final int index;
  final int? value;
  final bool isGiven;
  final Set<int> notes;
  final bool isError;
  final bool isSelected;
  final bool isPeer;
  final bool isSameNumber;
  final bool isInvalid;
  final bool isCompleted;
  final VoidCallback onTap;

  const SudokuCellWidget({
    super.key,
    required this.index,
    required this.value,
    required this.isGiven,
    required this.notes,
    required this.isError,
    required this.isSelected,
    required this.isPeer,
    required this.isSameNumber,
    required this.isInvalid,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  State<SudokuCellWidget> createState() => _SudokuCellWidgetState();
}

class _SudokuCellWidgetState extends State<SudokuCellWidget>
    with TickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _popScale = Tween<double>(
    begin: 0.4,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _popController, curve: AppCurves.spring));

  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.16,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.16,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 60,
    ),
  ]).animate(_pulseController);

  @override
  void initState() {
    super.initState();
    // Empty cells also need their controllers ready before they are disposed.
    _popController = AnimationController(
      duration: AppDurations.cellPop,
      vsync: this,
      value: 1,
    );
    _pulseController = AnimationController(
      duration: AppDurations.slow,
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(SudokuCellWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != null) {
      _popController.forward(from: 0);
    }
    if (!oldWidget.isCompleted && widget.isCompleted) {
      _pulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    Color backgroundColor;
    if (widget.isInvalid || widget.isError) {
      backgroundColor = AppTheme.errorCellColor(brightness);
    } else if (widget.isSelected) {
      backgroundColor = AppTheme.selectedCellColor(brightness);
    } else if (widget.isSameNumber) {
      backgroundColor = AppTheme.sameNumberCellColor(brightness);
    } else if (widget.isPeer) {
      backgroundColor = AppTheme.peerCellColor(brightness);
    } else {
      backgroundColor = Colors.transparent;
    }

    Color textColor;
    if (widget.isError || widget.isInvalid) {
      textColor = AppTheme.errorNumberColor(brightness);
    } else if (widget.isGiven) {
      textColor = AppTheme.givenNumberColor(brightness);
    } else {
      textColor = AppTheme.userNumberColor(brightness);
    }

    final accent = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: _buildSemanticLabel(),
        button: true,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: AppCurves.smooth,
          decoration: BoxDecoration(
            color: backgroundColor,
            border: widget.isSelected
                ? Border.all(color: accent, width: 2)
                : null,
            borderRadius: widget.isSelected
                ? BorderRadius.circular(AppRadius.xs)
                : BorderRadius.zero,
          ),
          child: Center(child: _buildContent(context, textColor)),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color textColor) {
    if (widget.value != null) {
      return ScaleTransition(
        scale: _popScale,
        child: ScaleTransition(
          scale: _pulseScale,
          child: Text(
            '${widget.value}',
            style: TextStyle(
              fontSize: 23,
              height: 1,
              fontWeight: widget.isGiven ? FontWeight.w500 : FontWeight.w400,
              letterSpacing: -0.5,
              color: textColor,
            ),
          ),
        ),
      );
    }

    if (widget.notes.isNotEmpty) {
      final noteColor = AppTheme.noteNumberColor(Theme.of(context).brightness);
      return Padding(
        padding: const EdgeInsets.all(2),
        child: GridView.count(
          crossAxisCount: 3,
          physics: const NeverScrollableScrollPhysics(),
          children: List.generate(9, (i) {
            final noteNum = i + 1;
            final hasNote = widget.notes.contains(noteNum);
            return Center(
              child: Text(
                hasNote ? '$noteNum' : '',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w400,
                  color: noteColor,
                ),
              ),
            );
          }),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  String _buildSemanticLabel() {
    final row = widget.index ~/ 9 + 1;
    final col = widget.index % 9 + 1;
    if (widget.value != null) {
      final status = widget.isGiven ? 'given' : 'entered';
      final error = widget.isError ? ', invalid' : '';
      return 'Row $row, Column $col, ${widget.value}, $status$error';
    }
    if (widget.notes.isNotEmpty) {
      final notesList = widget.notes.toList()..sort();
      return 'Row $row, Column $col, notes: ${notesList.join(', ')}';
    }
    return 'Row $row, Column $col, empty';
  }
}
