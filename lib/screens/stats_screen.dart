import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic/achievements.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../providers/stats_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import '../widgets/achievement_tile.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import '../widgets/stats_charts.dart';
import 'app_shell.dart';
import 'home_screen.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  Difficulty? _picked;

  @override
  Widget build(BuildContext context) {
    final games = ref.watch(statsProvider);
    final summary = ref.read(statsProvider.notifier).getSummary();
    final theme = Theme.of(context);
    final achievements = achievementsFor(games, summary);
    final unlocked = achievements.where((a) => a.unlocked).length;

    return PageBody(
      children: [
        Semantics(
          header: true,
          child: Text('Statistics', style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.md),
        if (games.isEmpty)
          const _EmptyState()
        else ...[
          _overview(summary),
          const SizedBox(height: AppSpacing.sm),
          _charts(context, games, summary),
        ],
        SectionTitle(
          'Achievements',
          trailing: Text(
            '$unlocked of ${achievements.length}',
            style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary(theme.brightness)),
          ),
        ),
        TileGrid(
          minTileWidth: 260,
          maxColumns: 3,
          children: [
            for (final a in achievements) AchievementTile(achievement: a),
          ],
        ),
        if (games.isNotEmpty) ...[
          const SectionTitle('Recent games'),
          TileGrid(
            minTileWidth: 340,
            maxColumns: 2,
            children: [
              for (final g in games.reversed.take(10)) _RecentGame(game: g),
            ],
          ),
        ],
      ],
    );
  }

  Widget _overview(StatsSummary s) => TileGrid(
        minTileWidth: 138,
        children: [
          _Figure(
            icon: Icons.check_circle_rounded,
            value: '${s.totalGames}',
            label: 'Solved',
          ),
          _Figure(
            icon: Icons.emoji_events_rounded,
            value: '${(s.winRate * 100).round()}%',
            label: 'Win rate',
          ),
          _Figure(
            icon: Icons.auto_awesome_rounded,
            value: '${s.perfectGames}',
            label: 'Perfect games',
          ),
          _Figure(
            icon: Icons.local_fire_department_rounded,
            value: '${s.currentStreak}',
            label: 'Streak (best ${s.bestStreak})',
          ),
        ],
      );

  Widget _charts(BuildContext context, List<GameStats> games, StatsSummary s) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final picked = _picked ?? games.last.difficulty;
    var series = games.where((g) => g.difficulty == picked).toList();
    if (series.length > 15) series = series.sublist(series.length - 15);
    final best = s.bestTimes[picked];
    final average = s.averageTimes[picked];

    final times = AppCard(
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Solve times', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final d in Difficulty.values)
                ChoiceChip(
                  label: Text(d.label),
                  selected: d == picked,
                  onSelected: (_) => setState(() => _picked = d),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            best == null
                ? 'No ${picked.label} games solved yet'
                : 'Best ${formatClock(best)}  ·  Average '
                    '${formatClock(Duration(seconds: average!.round()))}',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: AppTheme.textSecondary(b)),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 170,
            child: series.isEmpty
                ? Center(
                    child: DifficultyBars(difficulty: picked, height: 56))
                : SolveTimeChart(
                    games: series, color: AppTheme.difficulty(picked, b)),
          ),
        ],
      ),
    );
    final activity = AppCard(
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Solved in the last 7 days', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 200,
            child: ActivityChart(games: games, today: DateTime.now()),
          ),
        ],
      ),
    );
    if (MediaQuery.sizeOf(context).width < AppLayout.twoColumns) {
      return Column(
        children: [times, const SizedBox(height: AppSpacing.sm), activity],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: times),
        const SizedBox(width: AppSpacing.sm),
        Expanded(flex: 5, child: activity),
      ],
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
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(value,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            Text(
              label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppTheme.textSecondary(theme.brightness)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentGame extends StatelessWidget {
  final GameStats game;

  const _RecentGame({required this.game});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: AppTheme.textSecondary(theme.brightness));
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Center(
                  child: DifficultyBars(
                      difficulty: game.difficulty, height: 24)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.isDailyChallenge
                        ? 'Daily · ${game.difficulty.label}'
                        : game.difficulty.label,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    game.isPerfect
                        ? 'Perfect game'
                        : '${plural(game.mistakes, 'mistake')} · '
                            '${plural(game.hintsUsed, 'hint')}',
                    style: muted,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatClock(game.timeElapsed),
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(_ago(game.completedAt), style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _ago(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat.MMMd().format(date);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shell = ShellScope.maybeOf(context);
    return AppCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          const ExcludeSemantics(child: PenguinLogo(size: 120)),
          const SizedBox(height: AppSpacing.md),
          Text('No games yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Solve your first puzzle and your times will show up here.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: AppTheme.textSecondary(theme.brightness)),
          ),
          if (shell != null) ...[
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => shell.goTo(0),
              child: const Text('Choose a puzzle'),
            ),
          ],
        ],
      ),
    );
  }
}
