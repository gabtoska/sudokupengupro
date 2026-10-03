import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'penguin_logo.dart';
import 'pressable.dart';

enum PenguinMood { encouraging, celebrating, thinking, gentle }

/// A companion and the game counters share one compact surface above the board.
class PenguinCoach extends StatelessWidget {
  final String message;
  final PenguinMood mood;
  final int mistakes;
  final int mistakeLimit;
  final int moveCount;
  final int hintsRemaining;
  final VoidCallback? onHint;

  const PenguinCoach({
    super.key,
    required this.message,
    required this.mood,
    required this.mistakes,
    required this.mistakeLimit,
    required this.moveCount,
    required this.hintsRemaining,
    this.onHint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = switch (mood) {
      PenguinMood.gentle => colors.error,
      PenguinMood.thinking => colors.secondary,
      _ => colors.primary,
    };
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: reducedMotion ? Duration.zero : AppDurations.medium,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: accent.withValues(alpha: 0.2)),
        boxShadow: AppShadows.soft(theme.brightness),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final speech = Row(
            children: [
              ExcludeSemantics(
                child: PenguinLogo(
                  size: 64,
                  backdrop: false,
                  animated: true,
                  expression: switch (mood) {
                    PenguinMood.celebrating => PenguinExpression.happy,
                    PenguinMood.gentle => PenguinExpression.sad,
                    PenguinMood.thinking => PenguinExpression.thinking,
                    PenguinMood.encouraging => PenguinExpression.neutral,
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  label: 'Pengu says: $message',
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          switch (mood) {
                            PenguinMood.gentle => "YOU'VE GOT THIS",
                            PenguinMood.thinking => 'A LITTLE HELP',
                            PenguinMood.celebrating => 'HAPPY FLIPPERS!',
                            PenguinMood.encouraging => "PENGU'S CORNER",
                          },
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: reducedMotion
                              ? Duration.zero
                              : AppDurations.medium,
                          child: Align(
                            key: ValueKey(message),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              message,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
          final stats = Row(
            children: [
              Expanded(
                child: _CoachStat(
                  icon: Icons.favorite_rounded,
                  label: 'Mistakes',
                  value: mistakeLimit > 0
                      ? '$mistakes/$mistakeLimit'
                      : '$mistakes',
                  accent: mistakes > 0 ? colors.error : colors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _CoachStat(
                  icon: Icons.touch_app_rounded,
                  label: 'Moves',
                  value: '$moveCount',
                  accent: colors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _CoachStat(
                  icon: Icons.lightbulb_outline_rounded,
                  label: 'Hints',
                  value: '$hintsRemaining',
                  accent: colors.secondary,
                  onTap: onHint,
                ),
              ),
            ],
          );
          if (constraints.maxWidth >= 660 &&
              MediaQuery.textScalerOf(context).scale(14) <= 20) {
            return Row(
              children: [
                Expanded(flex: 5, child: speech),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 4, child: stats),
              ],
            );
          }
          return Column(
            children: [
              speech,
              const SizedBox(height: AppSpacing.xs),
              stats,
            ],
          );
        },
      ),
    );
  }
}

class _CoachStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback? onTap;

  const _CoachStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: onTap != null ? 'Ask Pengu for a hint' : '$label: $value',
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.07),
              borderRadius: AppRadius.brSm,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 15, color: accent),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.textSecondary(theme.brightness),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
