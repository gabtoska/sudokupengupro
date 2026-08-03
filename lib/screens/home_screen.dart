import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/difficulty.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/gradient_background.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

const _difficultyColors = {
  Difficulty.easy: AppColors.diffEasy,
  Difficulty.medium: AppColors.diffMedium,
  Difficulty.hard: AppColors.diffHard,
  Difficulty.expert: AppColors.diffExpert,
};

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openGame(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    ref.watch(statsProvider); // rebuild when stats change
    final summary = ref.read(statsProvider.notifier).getSummary();
    final gameNotifier = ref.read(gameProvider.notifier);
    final storage = ref.read(storageServiceProvider);
    final theme = Theme.of(context);

    final hasSavedGame = storage.loadCurrentGame() != null;
    final dateKey = DateTime.now().toIso8601String().substring(0, 10);
    final dailyDone = storage.isDailyCompleted(dateKey);

    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                isDark: settings.isDarkMode,
                onToggleTheme: () =>
                    ref.read(settingsProvider.notifier).toggleDarkMode(),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Center(child: PenguinLogo(size: 156, animated: true)),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Ready to solve?',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.textSecondary(theme.brightness),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (hasSavedGame) ...[
                _ResumeCard(
                  onResume: () {
                    gameNotifier.loadSavedGame();
                    _openGame(context);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              _DailyChallengeCard(
                isCompleted: dailyDone,
                onTap: dailyDone
                    ? null
                    : () {
                        gameNotifier.newGame(Difficulty.easy, isDaily: true);
                        _openGame(context);
                      },
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionLabel('New Game'),
              const SizedBox(height: AppSpacing.sm),
              ...Difficulty.values.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _DifficultyCard(
                    difficulty: d,
                    bestTime: summary.bestTimes[d],
                    onTap: () {
                      gameNotifier.newGame(d);
                      _openGame(context);
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: _MenuButton(
                      icon: Icons.insights_rounded,
                      label: 'Stats',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StatsScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _MenuButton(
                      icon: Icons.tune_rounded,
                      label: 'Settings',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              if (summary.totalGames > 0) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  '${summary.totalGames} games played  ·  '
                  '${summary.currentStreak} day streak',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textTertiary(theme.brightness),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const _Header({required this.isDark, required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sudoku',
                style: theme.textTheme.headlineLarge?.copyWith(height: 1.05),
              ),
              ShaderMask(
                shaderCallback: (bounds) =>
                    AppGradients.accent.createShader(bounds),
                child: Text(
                  'Pingu Pro',
                  style: theme.textTheme.headlineLarge
                      ?.copyWith(height: 1.05, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        Pressable(
          onTap: onToggleTheme,
          pressedScale: 0.88,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.surface(theme.brightness),
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppTheme.border(theme.brightness), width: 1),
              boxShadow: AppShadows.soft(theme.brightness),
            ),
            child: AnimatedSwitcher(
              duration: AppDurations.medium,
              transitionBuilder: (child, anim) =>
                  RotationTransition(turns: anim, child: child),
              child: Icon(
                isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                key: ValueKey(isDark),
                size: 22,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// A colored, gradient-filled rounded icon tile used as card leading art.
class _IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _IconTile({required this.icon, required this.color, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.forColor(color),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.glow(color, opacity: 0.32),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final VoidCallback onResume;
  const _ResumeCard({required this.onResume});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onResume,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: AppGradients.accent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.glow(theme.colorScheme.primary, opacity: 0.4),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue Game',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pick up where you left off',
                    style: TextStyle(
                      color: Color(0xE6FFFFFF),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback? onTap;

  const _DailyChallengeCard({required this.isCompleted, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMMM d').format(DateTime.now());
    final brightness = theme.brightness;

    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppTheme.surface(brightness),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isCompleted
                ? AppTheme.border(brightness)
                : AppColors.brandAmber.withValues(alpha: 0.4),
            width: 1,
          ),
          boxShadow: AppShadows.card(brightness),
        ),
        child: Row(
          children: [
            _IconTile(
              icon: isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.today_rounded,
              color: isCompleted ? AppColors.brandMint : AppColors.brandAmber,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Challenge',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isCompleted ? 'Completed today · nice!' : dateStr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary(brightness),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (!isCompleted)
              Icon(Icons.chevron_right_rounded,
                  color: AppTheme.textTertiary(brightness)),
          ],
        ),
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  final Difficulty difficulty;
  final Duration? bestTime;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.difficulty,
    this.bestTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final color = _difficultyColors[difficulty]!;

    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: AppTheme.surface(brightness),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppTheme.border(brightness), width: 1),
          boxShadow: AppShadows.soft(brightness),
        ),
        child: Row(
          children: [
            _IconTile(icon: Icons.grid_view_rounded, color: color, size: 46),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    difficulty.label,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bestTime != null
                        ? 'Best  ${_formatDuration(bestTime!)}'
                        : '${difficulty.cellsToRemove} empty cells',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary(brightness),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded, size: 16, color: color),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) => '${d.inMinutes}m ${d.inSeconds % 60}s';
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppTheme.surface(brightness),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppTheme.border(brightness), width: 1),
          boxShadow: AppShadows.soft(brightness),
        ),
        child: Column(
          children: [
            Icon(icon, size: 26, color: theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
