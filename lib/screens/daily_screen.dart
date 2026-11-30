import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/streaks.dart';
import '../logic/sudoku_generator.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import '../widgets/pressable.dart';
import 'game_launcher.dart';
import 'home_screen.dart';

/// Month calendar of daily puzzles. Any past day can be played, but only a
/// puzzle solved on its own day extends the streak.
class DailyScreen extends ConsumerStatefulWidget {
  const DailyScreen({super.key});

  @override
  ConsumerState<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends ConsumerState<DailyScreen> {
  late DateTime _selected;
  late DateTime _month;

  static DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    _selected = _today;
    _month = DateTime(_selected.year, _selected.month);
  }

  void _shift(int months) => setState(
      () => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    ref.watch(statsProvider);
    final summary = ref.read(statsProvider.notifier).getSummary();
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppLayout.twoColumns;
    final calendar = _calendar(context);
    final side = [
      _dayCard(context),
      const SizedBox(height: AppSpacing.sm),
      TileGrid(
        minTileWidth: 120,
        maxColumns: 2,
        children: [
          _Figure(
            icon: Icons.local_fire_department_rounded,
            value: plural(summary.currentStreak, 'day'),
            label: 'Current streak',
          ),
          _Figure(
            icon: Icons.emoji_events_rounded,
            value: plural(summary.bestStreak, 'day'),
            label: 'Best streak',
          ),
        ],
      ),
    ];
    return PageBody(
      maxWidth: wide ? AppLayout.contentMax : 520,
      children: [
        Semantics(
          header: true,
          child: Text('Daily challenge', style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.md),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: calendar),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 4, child: Column(children: side)),
            ],
          )
        else ...[
          calendar,
          const SizedBox(height: AppSpacing.sm),
          ...side,
        ],
      ],
    );
  }

  Widget _calendar(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final storage = ref.watch(storageServiceProvider);
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final lead = (DateTime(_month.year, _month.month).weekday - first) % 7;
    final today = _today;
    final isCurrent = _month.year == today.year && _month.month == today.month;
    final solved = [
      for (var d = 1; d <= days; d++)
        storage.isDailyCompleted(dateKey(DateTime(_month.year, _month.month, d))),
    ];
    final count = solved.where((s) => s).length;

    Widget day(int slot) {
      final d = slot - lead + 1;
      if (d < 1 || d > days) return const SizedBox.shrink();
      final date = DateTime(_month.year, _month.month, d);
      return _DayCell(
        date: date,
        done: solved[d - 1],
        isToday: date == today,
        selected: date == _selected,
        onTap: date.isAfter(today)
            ? null
            : () => setState(() => _selected = date),
      );
    }

    return AppCard(
      radius: AppRadius.xl,
      child: Column(
        children: [
          Row(
            children: [
              CircleIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous month',
                onTap: () => _shift(-1),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_month),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '$count of $days solved',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppTheme.textSecondary(b)),
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: isCurrent ? 0.35 : 1,
                child: IgnorePointer(
                  ignoring: isCurrent,
                  child: ExcludeFocus(
                    excluding: isCurrent,
                    child: CircleIconButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'Next month',
                      onTap: () => _shift(1),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      MaterialLocalizations.of(context)
                          .narrowWeekdays[(first + i) % 7],
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: AppTheme.textSecondary(b)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var w = 0; w < ((lead + days) / 7).ceil(); w++)
            Row(
              children: [
                for (var i = 0; i < 7; i++) Expanded(child: day(w * 7 + i)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _dayCard(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final done =
        ref.watch(storageServiceProvider).isDailyCompleted(dateKey(_selected));
    final difficulty = SudokuGenerator.dailyDifficulty(_selected);
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            DateFormat('EEEE, MMMM d').format(_selected),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              DifficultyBars(difficulty: difficulty, height: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  done ? '${difficulty.label} · Solved' : difficulty.label,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppTheme.textSecondary(b)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (done)
            OutlinedButton.icon(
              onPressed: () => playDaily(context, ref, _selected),
              icon: const Icon(Icons.replay_rounded, size: 20),
              label: const Text('Play again'),
            )
          else
            ElevatedButton.icon(
              onPressed: () => playDaily(context, ref, _selected),
              icon: const Icon(Icons.play_arrow_rounded, size: 22),
              label: Text(_selected == _today ? 'Play today' : 'Play this day'),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool done;
  final bool isToday;
  final bool selected;
  final VoidCallback? onTap;

  const _DayCell({
    required this.date,
    required this.done,
    required this.isToday,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final accent = theme.colorScheme.primary;
    final ink = done
        ? theme.colorScheme.onPrimary
        : onTap == null
            ? AppTheme.textTertiary(b).withValues(alpha: 0.6)
            : isToday
                ? accent
                : theme.colorScheme.onSurface;
    return Pressable(
      onTap: onTap,
      radius: AppRadius.pill,
      pressedScale: 0.9,
      selected: selected,
      semanticLabel: '${DateFormat('MMMM d').format(date)}'
          '${isToday ? ', today' : ''}${done ? ', solved' : ''}',
      child: SizedBox(
        height: 46,
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? accent
                  : selected
                      ? theme.colorScheme.primaryContainer
                      : null,
              border: selected
                  ? Border.all(
                      color: done ? theme.colorScheme.onSurface : accent,
                      width: 2)
                  : null,
            ),
            child: Text(
              '${date.day}',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    isToday || done ? FontWeight.w800 : FontWeight.w500,
                color: ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Figure({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: theme.textTheme.titleLarge),
          Text(
            label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppTheme.textSecondary(theme.brightness)),
          ),
        ],
      ),
    );
  }
}
