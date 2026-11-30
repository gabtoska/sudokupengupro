import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/streaks.dart';
import '../models/difficulty.dart';
import '../models/saved_game.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import '../widgets/mini_board.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import 'game_launcher.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(statsProvider);
    final summary = ref.read(statsProvider.notifier).getSummary();
    final saved = ref.watch(savedGameProvider);
    final preferred =
        ref.watch(settingsProvider.select((s) => s.defaultDifficulty));

    final hero = saved != null
        ? _ContinueCard(saved: saved)
        : _QuickPlayCard(difficulty: preferred);
    final daily = _DailyCard(streak: summary.currentStreak);
    final levels = TileGrid(
      minTileWidth: 138,
      children: [
        for (final d in Difficulty.values)
          _DifficultyTile(
            difficulty: d,
            best: summary.bestTimes[d],
            preferred: d == preferred,
          ),
      ],
    );

    final wide = MediaQuery.sizeOf(context).width >= AppLayout.twoColumns;
    final sections = <Widget>[
      const _Header(),
      const SizedBox(height: AppSpacing.lg),
      if (wide)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 6, child: hero),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 5, child: daily),
            ],
          ),
        )
      else ...[
        hero,
        const SizedBox(height: AppSpacing.sm),
        daily,
      ],
      const SectionTitle('New game'),
      levels,
    ];

    return PageBody(
      children: reduceMotion(context)
          ? sections
          : sections
              .animate(interval: 50.ms)
              .fadeIn(duration: 260.ms)
              .moveY(begin: 12, curve: Curves.easeOutCubic),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final hour = DateTime.now().hour;
    final greeting = hour < 5
        ? 'Up late?'
        : hour < 12
            ? 'Good morning'
            : hour < 18
                ? 'Good afternoon'
                : 'Good evening';
    final dark = b == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: AppTheme.textSecondary(b)),
              ),
              Text.rich(
                TextSpan(
                  text: 'Sudoku ',
                  children: [
                    TextSpan(
                      text: 'Pingu Pro',
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ],
                ),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        CircleIconButton(
          icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          tooltip: dark ? 'Use light theme' : 'Use dark theme',
          onTap: () => ref.read(settingsProvider.notifier).update((s) =>
              s.copyWith(themeMode: dark ? ThemeMode.light : ThemeMode.dark)),
        ),
      ],
    );
  }
}

/// The accent-filled card at the top of home.
class _HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String action;
  final Widget art;
  final double? progress;
  final VoidCallback onTap;

  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.action,
    required this.art,
    required this.onTap,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    final accent = theme.colorScheme.primary;
    return AppCard(
      onTap: onTap,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      // Dark theme uses a flat accent: shading it would cost text contrast.
      gradient: theme.brightness == Brightness.light
          ? AppGradients.accent(accent)
          : LinearGradient(colors: [accent, accent]),
      semanticLabel: '$action. $title, $subtitle',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(color: ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              art,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (progress != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: ink,
                backgroundColor: ink.withValues(alpha: 0.25),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow_rounded, size: 20, color: accent),
                const SizedBox(width: 6),
                Text(
                  action,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  final SavedGame saved;

  const _ContinueCard({required this.saved});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = saved.puzzle;
    return _HeroCard(
      title: p.isDailyChallenge
          ? 'Daily · ${p.difficulty.label}'
          : '${p.difficulty.label} game',
      subtitle: '${(p.progress * 100).floor()}% done  ·  '
          '${formatClock(saved.elapsed)}',
      action: 'Continue',
      progress: p.progress,
      onTap: () => continueGame(context, ref),
      art: MiniBoard(
        puzzle: p,
        size: 84,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }
}

class _QuickPlayCard extends ConsumerWidget {
  final Difficulty difficulty;

  const _QuickPlayCard({required this.difficulty});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _HeroCard(
      title: 'Ready to solve?',
      subtitle: 'A fresh ${difficulty.label} puzzle is waiting',
      action: 'Play ${difficulty.label}',
      onTap: () => playDifficulty(context, ref, difficulty),
      art: const ExcludeSemantics(
        child: PenguinLogo(size: 108, animated: true),
      ),
    );
  }
}

class _DailyCard extends ConsumerWidget {
  final int streak;

  const _DailyCard({required this.streak});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final storage = ref.watch(storageServiceProvider);
    final today = DateTime.now();
    final done = storage.isDailyCompleted(dateKey(today));
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: done ? null : () => playDaily(context, ref, today),
      semanticLabel: done
          ? null
          : "Play today's daily challenge. ${plural(streak, 'day')} streak",
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily challenge', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      done
                          ? 'Solved. See you tomorrow!'
                          : DateFormat('EEEE, MMMM d').format(today),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: AppTheme.textSecondary(b)),
                    ),
                  ],
                ),
              ),
              _StreakPill(streak: streak),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 6; i >= 0; i--)
                _DayDot(
                  date: DateTime(today.year, today.month, today.day - i),
                  isToday: i == 0,
                  done: storage.isDailyCompleted(dateKey(
                      DateTime(today.year, today.month, today.day - i))),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  final int streak;

  const _StreakPill({required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFFFC878) : const Color(0xFF7A4300);
    return Semantics(
      label: '${plural(streak, 'day')} streak',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF3A2C17) : const Color(0xFFFFE9C7),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department_rounded, size: 18, color: ink),
            const SizedBox(width: 4),
            Text(
              '$streak',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800, color: ink),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool done;

  const _DayDot({
    required this.date,
    required this.isToday,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final accent = theme.colorScheme.primary;
    return Semantics(
      label: '${DateFormat('EEEE').format(date)}, '
          '${done ? 'solved' : 'not solved'}',
      excludeSemantics: true,
      child: Column(
        children: [
          Text(
            DateFormat('EEEEE').format(date),
            textScaler: TextScaler.noScaling,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              color: isToday ? accent : AppTheme.textSecondary(b),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? accent : AppTheme.surfaceAlt(b),
              border: Border.all(
                color: done || isToday ? accent : AppTheme.border(b),
                width: isToday ? 2 : 1,
              ),
            ),
            child: done
                ? Icon(Icons.check_rounded,
                    size: 18, color: theme.colorScheme.onPrimary)
                : null,
          ),
        ],
      ),
    );
  }
}

class _DifficultyTile extends ConsumerWidget {
  final Difficulty difficulty;
  final Duration? best;
  final bool preferred;

  const _DifficultyTile({
    required this.difficulty,
    required this.best,
    required this.preferred,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final color = AppTheme.difficulty(difficulty, b);
    final detail = best == null ? 'Not solved' : 'Best ${formatClock(best!)}';
    return AppCard(
      onTap: () => playDifficulty(context, ref, difficulty),
      semanticLabel: 'New ${difficulty.label} game. $detail',
      borderColor: preferred ? color : null,
      child: Row(
        children: [
          DifficultyBars(difficulty: difficulty),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(difficulty.label,
                      style: theme.textTheme.titleMedium),
                ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppTheme.textSecondary(b)),
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Four rising bars, filled up to the difficulty level, so levels differ by
/// shape as well as color.
class DifficultyBars extends StatelessWidget {
  final Difficulty difficulty;
  final double height;

  const DifficultyBars({super.key, required this.difficulty, this.height = 26});

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final color = AppTheme.difficulty(difficulty, b);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: height * 0.26,
              height: height * (0.4 + 0.2 * i),
              margin: EdgeInsets.only(right: height * 0.14),
              decoration: BoxDecoration(
                color: i <= difficulty.index ? color : AppTheme.border(b),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
