import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import 'penguin_logo.dart';

enum PenguinMood { encouraging, celebrating, thinking, gentle }

/// Pengu's panel above the board: a running commentary plus the game counters.
///
/// Fills whatever height the game layout grants it. Tall panels show a heading
/// and progress; short ones keep just the penguin, the message and the hearts.
class PenguinCoach extends StatelessWidget {
  static const double fullHeight = 104;

  final String message;
  final PenguinMood mood;
  final int mistakes;
  final int mistakeLimit;
  final int moveCount;
  final double progress;

  const PenguinCoach({
    super.key,
    required this.message,
    required this.mood,
    required this.mistakes,
    required this.mistakeLimit,
    required this.moveCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent =
        mood == PenguinMood.gentle ? colors.error : colors.primary;
    final still = reduceMotion(context);

    return LayoutBuilder(builder: (context, box) {
      final full = box.maxHeight >= fullHeight;
      final penguin = ExcludeSemantics(
        child: PenguinLogo(
          size: full ? 60 : box.maxHeight - 10,
          backdrop: false,
          animated: true,
          expression: switch (mood) {
            PenguinMood.celebrating => PenguinExpression.happy,
            PenguinMood.gentle => PenguinExpression.sad,
            PenguinMood.thinking => PenguinExpression.thinking,
            PenguinMood.encouraging => PenguinExpression.neutral,
          },
        ),
      );
      final speech = Semantics(
        liveRegion: true,
        label: 'Pengu says: $message',
        excludeSemantics: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (full)
              Text(
                switch (mood) {
                  PenguinMood.gentle => "YOU'VE GOT THIS",
                  PenguinMood.thinking => 'A LITTLE HELP',
                  PenguinMood.celebrating => 'HAPPY FLIPPERS!',
                  PenguinMood.encouraging => "PENGU'S CORNER",
                },
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: still ? Duration.zero : AppDurations.medium,
                child: _FittedMessage(
                  key: ValueKey(message),
                  text: message,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      final hearts = _Hearts(
        count: mistakes,
        limit: mistakeLimit,
        size: full ? 18 : 15,
      );

      return Container(
        padding: EdgeInsets.symmetric(
            horizontal: full ? 10 : 6, vertical: full ? 8 : 4),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(full ? AppRadius.lg : AppRadius.md),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
          boxShadow: AppShadows.soft(theme.brightness),
        ),
        child: full
            ? Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        penguin,
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: speech),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(child: _Progress(value: progress)),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        plural(moveCount, 'move'),
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.textSecondary(theme.brightness),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      hearts,
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  penguin,
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: speech),
                        _Progress(value: progress, height: 4),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  hearts,
                ],
              ),
      );
    });
  }
}

/// Wraps to the available width, then shrinks if needed, so a message is
/// always shown whole, even with large text in a small panel.
class _FittedMessage extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _FittedMessage({super.key, required this.text, required this.style});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: box.maxWidth,
              child: Text(text, style: style),
            ),
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  final double value;
  final double height;

  const _Progress({required this.value, this.height = 8});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: reduceMotion(context) ? Duration.zero : AppDurations.medium,
        builder: (_, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          semanticsLabel: 'Puzzle progress',
          backgroundColor: AppTheme.border(Theme.of(context).brightness),
        ),
      ),
    );
  }
}

class _Hearts extends StatelessWidget {
  final int count;
  final int limit;
  final double size;

  const _Hearts({required this.count, required this.limit, required this.size});

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Semantics(
      label:
          limit > 0 ? '$count of $limit mistakes' : plural(count, 'mistake'),
      excludeSemantics: true,
      child: limit > 0 && limit <= 5
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < limit; i++)
                  Icon(
                    i < limit - count
                        ? Icons.favorite_rounded
                        : Icons.heart_broken_outlined,
                    size: size,
                    color: i < limit - count
                        ? AppTheme.errorNumberColor(b)
                        : AppTheme.textTertiary(b),
                  ),
              ],
            )
          : Text(
              limit > 0 ? '$count/$limit' : plural(count, 'mistake'),
              textScaler: TextScaler.noScaling,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: AppTheme.errorNumberColor(b)),
            ),
    );
  }
}
