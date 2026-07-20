import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
  }

  @override
  void didUpdateWidget(SudokuCellWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != null) {
      _scaleController.forward(from: 0);
    }
    if (oldWidget.isCompleted != widget.isCompleted && widget.isCompleted) {
      _scaleController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final theme = Theme.of(context);

    Color backgroundColor;
    if (widget.isSelected) {
      backgroundColor = AppTheme.selectedCellColor(brightness);
    } else if (widget.isInvalid) {
      backgroundColor = AppTheme.errorCellColor(brightness);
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

    final textTheme = theme.textTheme;

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        label: _buildSemanticLabel(),
        button: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: backgroundColor,
          child: widget.value != null
              ? Center(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Text(
                      '${widget.value}',
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                        fontWeight:
                            widget.isGiven ? FontWeight.w700 : FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                )
              : widget.notes.isNotEmpty
                  ? Padding(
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
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.noteNumberColor(brightness),
                              ),
                            ),
                          );
                        }),
                      ),
                    )
                  : const SizedBox.shrink(),
        ),
      ),
    );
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
