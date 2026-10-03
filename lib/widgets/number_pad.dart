import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

/// The bottom number keypad. Each digit is a floating, spring-pressed tile
/// that shows how many of that number remain. In notes mode the pad shifts to
/// an accent-tinted palette so the current mode is unmistakable.
class NumberPad extends StatelessWidget {
  final int columns;
  final List<int> remainingCounts;
  final bool notesMode;
  final ValueChanged<int> onNumberTap;

  const NumberPad({
    super.key,
    required this.remainingCounts,
    required this.notesMode,
    required this.onNumberTap,
    this.columns = 9,
  }) : assert(columns == 3 || columns == 9);

  @override
  Widget build(BuildContext context) {
    // Give enlarged digits space instead of squeezing them into nine tiny keys.
    final columnCount = MediaQuery.textScalerOf(context).scale(24) > 32
        ? 3
        : columns;
    Widget key(int i) {
      final number = i + 1;
      final remaining = remainingCounts[i];
      final isComplete = remaining <= 0;
      return _NumberKey(
        number: number,
        remaining: remaining,
        isComplete: isComplete,
        notesMode: notesMode,
        onTap: isComplete ? null : () => onNumberTap(number),
      );
    }

    if (columnCount == 3) {
      return Column(
        children: List.generate(
          3,
          (row) => Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : AppSpacing.xs),
            child: Row(
              children: List.generate(
                3,
                (col) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: col == 0 ? 0 : AppSpacing.xs,
                    ),
                    child: key(row * 3 + col),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Row(
      children: List.generate(9, (i) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
            child: key(i),
          ),
        );
      }),
    );
  }
}

class _NumberKey extends StatelessWidget {
  final int number;
  final int remaining;
  final bool isComplete;
  final bool notesMode;
  final VoidCallback? onTap;

  const _NumberKey({
    required this.number,
    required this.remaining,
    required this.isComplete,
    required this.notesMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final accent = notesMode
        ? theme.colorScheme.secondary
        : theme.colorScheme.primary;

    final Color numberColor;
    if (isComplete) {
      numberColor = AppTheme.textTertiary(brightness);
    } else {
      numberColor = accent;
    }

    return Semantics(
      label:
          'Number $number, '
          '${isComplete ? "complete" : "$remaining remaining"}'
          '${notesMode ? ", notes mode" : ""}',
      button: true,
      enabled: onTap != null,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.92,
        child: AnimatedOpacity(
          duration: AppDurations.medium,
          opacity: isComplete ? 0.4 : 1,
          child: AnimatedContainer(
            duration: AppDurations.medium,
            curve: AppCurves.smooth,
            height:
                (MediaQuery.textScalerOf(context).scale(24) +
                        MediaQuery.textScalerOf(context).scale(12) +
                        20)
                    .clamp(60.0, double.infinity),
            decoration: BoxDecoration(
              color: notesMode && !isComplete
                  ? accent.withValues(alpha: 0.12)
                  : AppTheme.surface(brightness),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: notesMode && !isComplete
                    ? accent.withValues(alpha: 0.45)
                    : AppTheme.border(brightness),
                width: notesMode && !isComplete ? 1.5 : 1,
              ),
              boxShadow: isComplete ? null : AppShadows.soft(brightness),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 24,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: numberColor,
                  ),
                ),
                const SizedBox(height: 3),
                if (!isComplete)
                  Text(
                    '$remaining',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textTertiary(brightness),
                    ),
                  )
                else
                  Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: AppTheme.textTertiary(brightness),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
