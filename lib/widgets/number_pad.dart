import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

/// The digit keys, arranged in [columns]. Each shows how many of that digit
/// are still to place. In notes mode the pad switches to an accent tint.
class NumberPad extends StatelessWidget {
  static const double gap = 8;

  final int columns;
  final double keyHeight;
  final List<int> remaining;
  final bool notesMode;
  final int? activeDigit;
  final ValueChanged<int> onTap;

  /// Fills the spare tenth slot of a five-column pad.
  final VoidCallback? onErase;

  const NumberPad({
    super.key,
    required this.columns,
    required this.keyHeight,
    required this.remaining,
    required this.notesMode,
    required this.activeDigit,
    required this.onTap,
    this.onErase,
  });

  static int rowsFor(int columns) => (9 / columns).ceil();

  static double heightFor(int columns, double keyHeight) =>
      rowsFor(columns) * (keyHeight + gap) - gap;

  @override
  Widget build(BuildContext context) {
    final rows = rowsFor(columns);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows; r++)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : gap),
            child: SizedBox(
              height: keyHeight,
              child: Row(
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: gap),
                    Expanded(child: _slot(context, r * columns + c + 1)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _slot(BuildContext context, int n) {
    if (n > 9) {
      return Pressable(
        onTap: onErase,
        radius: AppRadius.md,
        pressedScale: 0.92,
        semanticLabel: 'Erase',
        child: _KeyFace(
          child: Icon(Icons.backspace_outlined,
              size: 20, color: Theme.of(context).colorScheme.onSurface),
        ),
      );
    }
    final theme = Theme.of(context);
    final left = remaining[n - 1];
    final done = left <= 0;
    final active = activeDigit == n;
    final accent = theme.colorScheme.primary;
    final ink = active
        ? theme.colorScheme.onPrimary
        : done
            ? AppTheme.textTertiary(theme.brightness)
            : accent;
    return Pressable(
      onTap: done && !notesMode ? null : () => onTap(n),
      radius: AppRadius.md,
      pressedScale: 0.92,
      selected: activeDigit == null ? null : active,
      semanticLabel: '$n, ${done ? 'complete' : '$left left'}'
          '${notesMode ? ', notes' : ''}',
      child: _KeyFace(
        fill: active
            ? accent
            : notesMode
                ? theme.colorScheme.primaryContainer
                : null,
        outline: notesMode ? accent.withValues(alpha: 0.5) : null,
        faded: done,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$n',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: (keyHeight * 0.44).clamp(20.0, 34.0),
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              if (keyHeight >= 44)
                done
                    ? Icon(Icons.check_rounded, size: 13, color: ink)
                    : Text(
                        '$left',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? ink
                              : AppTheme.textTertiary(theme.brightness),
                        ),
                      ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyFace extends StatelessWidget {
  final Widget child;
  final Color? fill;
  final Color? outline;
  final bool faded;

  const _KeyFace({
    required this.child,
    this.fill,
    this.outline,
    this.faded = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return AnimatedContainer(
      duration: AppDurations.fast,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill ?? (faded ? AppTheme.surfaceAlt(b) : AppTheme.surface(b)),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: outline ?? AppTheme.border(b)),
        boxShadow: faded ? null : AppShadows.soft(b),
      ),
      child: child,
    );
  }
}
