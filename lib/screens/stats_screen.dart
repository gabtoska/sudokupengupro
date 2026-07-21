import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../providers/stats_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/gradient_background.dart';
import '../widgets/pressable.dart';

const _difficultyColors = {
  Difficulty.easy: AppColors.diffEasy,
  Difficulty.medium: AppColors.diffMedium,
  Difficulty.hard: AppColors.diffHard,
  Difficulty.expert: AppColors.diffExpert,
};

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final summary = ref.read(statsProvider.notifier).getSummary();

    return GradientScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: CircleIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        title: const Text('Statistics'),
      ),
      body: SafeArea(
        top: false,
        child: stats.isEmpty
            ? const _EmptyState()
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xxl),
                children: [
                  _SummaryRow(summary: summary),
                  const SizedBox(height: AppSpacing.xl),
                  const _SectionHeader('Best Times'),
                  const SizedBox(height: AppSpacing.sm),
                  _GroupCard(
                    children: [
                      for (final d in Difficulty.values)
                        _StatLine(
                          difficulty: d,
                          title: d.label,
                          trailing: summary.bestTimes[d] != null
                              ? _formatDuration(summary.bestTimes[d]!)
                              : '—',
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _SectionHeader('Games Played'),
                  const SizedBox(height: AppSpacing.sm),
                  _GroupCard(
                    children: [
                      for (final d in Difficulty.values)
                        _StatLine(
                          difficulty: d,
                          title: d.label,
                          subtitle: summary.averageTimes[d] != null
                              ? 'Avg ${_formatDuration(Duration(seconds: summary.averageTimes[d]!.round()))}'
                              : 'No games',
                          trailing: '${summary.gamesPlayed[d] ?? 0}',
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const _SectionHeader('Recent Games'),
                  const SizedBox(height: AppSpacing.sm),
                  ...stats.reversed.take(10).map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _RecentGameCard(stat: s),
                        ),
                      ),
                ],
              ),
      ),
    );
  }

  String _formatDuration(Duration d) => '${d.inMinutes}m ${d.inSeconds % 60}s';
}

class _SummaryRow extends StatelessWidget {
  final StatsSummary summary;
  const _SummaryRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.grid_view_rounded,
            label: 'Total',
            value: '${summary.totalGames}',
            color: AppColors.brandBlue,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SummaryCard(
            icon: Icons.local_fire_department_rounded,
            label: 'Streak',
            value: '${summary.currentStreak}',
            color: AppColors.brandAmber,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SummaryCard(
            icon: Icons.emoji_events_rounded,
            label: 'Best',
            value: '${summary.bestStreak}',
            color: AppColors.brandMint,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppGradients.forColor(color),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              boxShadow: AppShadows.glow(color, opacity: 0.3),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppTheme.textTertiary(brightness),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;
  const _GroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final divided = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      divided.add(children[i]);
      if (i != children.length - 1) {
        divided.add(Divider(
          height: 1,
          thickness: 1,
          indent: AppSpacing.md,
          color: AppTheme.border(brightness).withValues(alpha: 0.6),
        ));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Column(children: divided),
    );
  }
}

class _StatLine extends StatelessWidget {
  final Difficulty difficulty;
  final String title;
  final String? subtitle;
  final String trailing;

  const _StatLine({
    required this.difficulty,
    required this.title,
    this.subtitle,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _difficultyColors[difficulty],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textTertiary(theme.brightness),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            trailing,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _RecentGameCard extends StatelessWidget {
  final GameStats stat;
  const _RecentGameCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final color = _difficultyColors[stat.difficulty]!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              stat.isDailyChallenge
                  ? Icons.today_rounded
                  : Icons.grid_view_rounded,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.isDailyChallenge
                      ? 'Daily Challenge'
                      : stat.difficulty.label,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${_formatDuration(stat.timeElapsed)} · '
                  '${stat.mistakes} mistakes · ${stat.hintsUsed} hints',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textTertiary(brightness),
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatDate(stat.completedAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textTertiary(brightness),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) => '${d.inMinutes}m ${d.inSeconds % 60}s';

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inHours < 1) return 'Just now';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.month}/${date.day}';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insights_rounded,
                size: 64, color: AppTheme.textTertiary(theme.brightness)),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No games yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppTheme.textSecondary(theme.brightness),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Complete your first puzzle to see stats here!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textTertiary(theme.brightness),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
