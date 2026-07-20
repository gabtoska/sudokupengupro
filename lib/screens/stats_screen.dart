import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../providers/stats_provider.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final summary = ref.read(statsProvider.notifier).getSummary();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SafeArea(
        child: stats.isEmpty
            ? _EmptyState(context)
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _SummaryCards(summary: summary),
                  const SizedBox(height: 16),
                  _SectionHeader(context, 'Best Times'),
                  Card(
                    child: Column(
                      children: Difficulty.values.map((d) {
                        final best = summary.bestTimes[d];
                        return ListTile(
                          leading: _DifficultyDot(difficulty: d),
                          title: Text(d.label),
                          trailing: Text(
                            best != null ? _formatDuration(best) : '—',
                            style:
                                Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(context, 'Games Played'),
                  Card(
                    child: Column(
                      children: Difficulty.values.map((d) {
                        final played = summary.gamesPlayed[d] ?? 0;
                        final avg = summary.averageTimes[d];
                        return ListTile(
                          leading: _DifficultyDot(difficulty: d),
                          title: Text(d.label),
                          subtitle: Text(
                            avg != null
                                ? 'Avg: ${_formatDuration(Duration(seconds: avg.round()))}'
                                : 'No games',
                          ),
                          trailing: Text(
                            '$played',
                            style:
                                Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(context, 'Recent Games'),
                  ...stats.reversed.take(10).map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: _DifficultyDot(difficulty: s.difficulty),
                            title: Text(
                              s.isDailyChallenge
                                  ? 'Daily Challenge'
                                  : s.difficulty.label,
                            ),
                            subtitle: Text(
                              '${_formatDuration(s.timeElapsed)} • '
                              '${s.mistakes} mistakes • '
                              '${s.hintsUsed} hints',
                            ),
                            trailing: Text(
                              _formatDate(s.completedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                      )),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _EmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.2),
            ),
            const SizedBox(height: 16),
            Text(
              'No games yet',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.5),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your first puzzle to see stats here!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.4),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _SectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s}s';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inHours < 1) return 'Just now';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.month}/${date.day}';
  }
}

class _SummaryCards extends StatelessWidget {
  final StatsSummary summary;

  const _SummaryCards({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.games_outlined,
            label: 'Total',
            value: '${summary.totalGames}',
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department,
            label: 'Streak',
            value: '${summary.currentStreak}',
            color: const Color(0xFFF5A623),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.emoji_events,
            label: 'Best Streak',
            value: '${summary.bestStreak}',
            color: const Color(0xFF5FC9A8),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.5),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyDot extends StatelessWidget {
  final Difficulty difficulty;

  const _DifficultyDot({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final colors = {
      Difficulty.easy: const Color(0xFF5FC9A8),
      Difficulty.medium: const Color(0xFF4A90E2),
      Difficulty.hard: const Color(0xFFF5A623),
      Difficulty.expert: const Color(0xFFE57373),
    };

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: colors[difficulty],
        shape: BoxShape.circle,
      ),
    );
  }
}
