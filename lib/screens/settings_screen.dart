import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/difficulty.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/gradient_background.dart';
import '../widgets/pressable.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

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
        title: const Text('Settings'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xxl),
          children: [
            const _SectionHeader('Appearance'),
            const SizedBox(height: AppSpacing.sm),
            _Group(children: [
              _SwitchRow(
                icon: settings.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppColors.brandViolet,
                title: 'Dark Mode',
                subtitle: 'Switch between light and dark themes',
                value: settings.isDarkMode,
                onChanged: (_) => n.toggleDarkMode(),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            const _SectionHeader('Audio'),
            const SizedBox(height: AppSpacing.sm),
            _Group(children: [
              _SwitchRow(
                icon: Icons.volume_up_rounded,
                color: AppColors.brandBlue,
                title: 'Sound Effects',
                subtitle: 'Tap, success, and error sounds',
                value: settings.soundEnabled,
                onChanged: (_) => n.toggleSound(),
              ),
              if (settings.soundEnabled)
                _SliderRow(
                  value: settings.soundVolume,
                  onChanged: n.setSoundVolume,
                ),
              _SwitchRow(
                icon: Icons.music_note_rounded,
                color: AppColors.brandMint,
                title: 'Background Music',
                subtitle: 'Calm lo-fi ambient loop',
                value: settings.musicEnabled,
                onChanged: (_) => n.toggleMusic(),
              ),
              if (settings.musicEnabled)
                _SliderRow(
                  value: settings.musicVolume,
                  onChanged: n.setMusicVolume,
                ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            const _SectionHeader('Gameplay'),
            const SizedBox(height: AppSpacing.sm),
            _Group(children: [
              _SwitchRow(
                icon: Icons.vibration_rounded,
                color: AppColors.brandViolet,
                title: 'Haptic Feedback',
                subtitle: 'Vibration on interactions',
                value: settings.hapticsEnabled,
                onChanged: (_) => n.toggleHaptics(),
              ),
              _SwitchRow(
                icon: Icons.filter_1_rounded,
                color: AppColors.brandBlue,
                title: 'Highlight Same Numbers',
                subtitle: 'Highlight cells with the same number',
                value: settings.highlightSameNumbers,
                onChanged: (_) => n.toggleHighlightSameNumbers(),
              ),
              _SwitchRow(
                icon: Icons.grid_view_rounded,
                color: AppColors.brandBlue,
                title: 'Highlight Peers',
                subtitle: 'Highlight row, column, and box',
                value: settings.highlightPeers,
                onChanged: (_) => n.toggleHighlightPeers(),
              ),
              _SwitchRow(
                icon: Icons.timer_outlined,
                color: AppColors.brandMint,
                title: 'Show Timer',
                subtitle: 'Display elapsed time during game',
                value: settings.showTimer,
                onChanged: (_) => n.toggleShowTimer(),
              ),
              _SwitchRow(
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.brandMint,
                title: 'Auto-Validate',
                subtitle: 'Check entries against the solution',
                value: settings.autoValidate,
                onChanged: (_) => n.toggleAutoValidate(),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            const _SectionHeader('Defaults'),
            const SizedBox(height: AppSpacing.sm),
            _Group(children: [
              _SelectRow<Difficulty>(
                icon: Icons.tune_rounded,
                color: AppColors.brandAmber,
                title: 'Default Difficulty',
                value: settings.defaultDifficulty,
                items: {for (final d in Difficulty.values) d: d.label},
                onChanged: (d) => n.setDefaultDifficulty(d),
              ),
              _SelectRow<int>(
                icon: Icons.favorite_rounded,
                color: AppColors.brandCoral,
                title: 'Mistake Limit',
                value: settings.mistakeLimit,
                items: {
                  for (final m in [0, 1, 3, 5, 10]) m: m == 0 ? 'Off' : '$m'
                },
                onChanged: (m) => n.setMistakeLimit(m),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            const _SectionHeader('Data'),
            const SizedBox(height: AppSpacing.sm),
            _Group(children: [
              _TapRow(
                icon: Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
                title: 'Clear All Stats',
                titleColor: theme.colorScheme.error,
                onTap: () => _showClearStatsDialog(context, ref),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Text(
                'Sudoku Pengu Pro · v1.0.0',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textTertiary(theme.brightness),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearStatsDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Stats?'),
        content: const Text(
          'This will permanently delete all your game history, best times, '
          'and streak data. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              ref.read(statsProvider.notifier).clearAllStats();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Stats cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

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
          indent: 60,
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

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _LeadingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          _LeadingIcon(icon: icon, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textTertiary(theme.brightness),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _SliderRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.textTertiary(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.only(
          left: AppSpacing.md, right: AppSpacing.md, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(Icons.volume_down_rounded, size: 20, color: color),
          Expanded(child: Slider(value: value, onChanged: onChanged)),
          Icon(Icons.volume_up_rounded, size: 20, color: color),
        ],
      ),
    );
  }
}

class _SelectRow<T> extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  const _SelectRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          _LeadingIcon(icon: icon, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(title,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              borderRadius: BorderRadius.circular(AppRadius.md),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
              icon: Icon(Icons.expand_more_rounded,
                  color: theme.colorScheme.primary),
              items: [
                for (final e in items.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TapRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final Color? titleColor;
  final VoidCallback onTap;

  const _TapRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        child: Row(
          children: [
            _LeadingIcon(icon: icon, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppTheme.textTertiary(theme.brightness)),
          ],
        ),
      ),
    );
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
