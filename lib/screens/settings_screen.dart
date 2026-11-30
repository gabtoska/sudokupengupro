import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/difficulty.dart';
import '../models/music_track.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../widgets/pressable.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    return PageBody(
      maxWidth: AppLayout.readingMax,
      children: [
        Semantics(
          header: true,
          child: Text('Settings', style: theme.textTheme.headlineSmall),
        ),
        const SectionTitle('Appearance'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) =>
                    n.update((s) => s.copyWith(themeMode: v.single)),
              ),
              const SizedBox(height: AppSpacing.lg),
              _PalettePicker(
                value: settings.palette,
                onChanged: (v) => n.update((s) => s.copyWith(palette: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _Group(
          children: [
            _SwitchRow(
              icon: Icons.animation_rounded,
              title: 'Reduce motion',
              subtitle: 'Turns off animations and confetti',
              value: settings.reduceMotion,
              onChanged: (v) => n.update((s) => s.copyWith(reduceMotion: v)),
            ),
          ],
        ),
        const SectionTitle('Gameplay'),
        _Group(
          children: [
            _SwitchRow(
              icon: Icons.check_circle_outline_rounded,
              title: 'Check entries',
              subtitle: 'Mark numbers that don\'t match the solution',
              value: settings.autoValidate,
              onChanged: (v) => n.update((s) => s.copyWith(autoValidate: v)),
            ),
            if (settings.autoValidate)
              _SelectRow<int>(
                icon: Icons.favorite_rounded,
                title: 'Mistake limit',
                value: settings.mistakeLimit,
                items: {
                  for (final m in [0, 1, 3, 5, 10]) m: m == 0 ? 'Off' : '$m',
                },
                onChanged: (v) => n.update((s) => s.copyWith(mistakeLimit: v)),
              ),
            _SwitchRow(
              icon: Icons.touch_app_rounded,
              title: 'Digit first',
              subtitle: 'Pick a number, then tap the cells to fill',
              value: settings.digitFirst,
              onChanged: (v) => n.update((s) => s.copyWith(digitFirst: v)),
            ),
            _SwitchRow(
              icon: Icons.edit_note_rounded,
              title: 'Tidy notes',
              subtitle: 'Remove a placed number from nearby notes',
              value: settings.autoRemoveNotes,
              onChanged: (v) => n.update((s) => s.copyWith(autoRemoveNotes: v)),
            ),
            _SwitchRow(
              icon: Icons.filter_1_rounded,
              title: 'Highlight same numbers',
              subtitle: 'Show every copy of the selected number',
              value: settings.highlightSameNumbers,
              onChanged: (v) =>
                  n.update((s) => s.copyWith(highlightSameNumbers: v)),
            ),
            _SwitchRow(
              icon: Icons.grid_view_rounded,
              title: 'Highlight row, column and box',
              subtitle: 'Shade the cells that affect the selected one',
              value: settings.highlightPeers,
              onChanged: (v) => n.update((s) => s.copyWith(highlightPeers: v)),
            ),
            _SwitchRow(
              icon: Icons.timer_outlined,
              title: 'Show timer',
              subtitle: 'Time is still recorded when hidden',
              value: settings.showTimer,
              onChanged: (v) => n.update((s) => s.copyWith(showTimer: v)),
            ),
            _SelectRow<Difficulty>(
              icon: Icons.signal_cellular_alt_rounded,
              title: 'Quick play difficulty',
              value: settings.defaultDifficulty,
              items: {for (final d in Difficulty.values) d: d.label},
              onChanged: (v) =>
                  n.update((s) => s.copyWith(defaultDifficulty: v)),
            ),
          ],
        ),
        const SectionTitle('Sound and touch'),
        _Group(
          children: [
            _SwitchRow(
              icon: Icons.volume_up_rounded,
              title: 'Sound effects',
              subtitle: 'Taps, chimes and errors',
              value: settings.soundEnabled,
              onChanged: (_) => n.toggleSound(),
            ),
            if (settings.soundEnabled)
              _SliderRow(
                label: 'Sound volume',
                value: settings.soundVolume,
                onChanged: n.setSoundVolume,
              ),
            _SwitchRow(
              icon: Icons.music_note_rounded,
              title: 'Background music',
              subtitle: 'Choose a soundtrack for your game',
              value: settings.musicEnabled,
              onChanged: (_) => n.toggleMusic(),
            ),
            _MusicTrackRow(
              track: settings.musicTrack,
              onTap: () => _showMusicPicker(context, ref),
            ),
            if (settings.musicEnabled)
              _SliderRow(
                label: 'Music volume',
                value: settings.musicVolume,
                onChanged: n.setMusicVolume,
              ),
            _SwitchRow(
              icon: Icons.vibration_rounded,
              title: 'Vibration',
              subtitle: 'On devices that support it',
              value: settings.hapticsEnabled,
              onChanged: (_) => n.toggleHaptics(),
            ),
          ],
        ),
        const SectionTitle('Keyboard'),
        const AppCard(child: _Shortcuts()),
        const SectionTitle('Data'),
        _Group(
          children: [
            _TapRow(
              icon: Icons.delete_outline_rounded,
              title: 'Clear all stats',
              onTap: () => _showClearStatsDialog(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  void _showMusicPicker(BuildContext context, WidgetRef ref) {
    final selected = ref.read(settingsProvider).musicTrack;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
                child: Text(
                  'Choose background music',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final track in MusicTrack.values)
                _MusicChoice(
                  track: track,
                  selected: track == selected,
                  onTap: () {
                    ref.read(settingsProvider.notifier).setMusicTrack(track);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'All tracks are licensed CC0 for commercial use. '
                  'Artist credits are included with the app.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary(Theme.of(context).brightness),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearStatsDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all stats?'),
        content: const Text(
          'This permanently deletes your game history, best times, streaks '
          "and achievements. It can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () {
              ref.read(statsProvider.notifier).clearAllStats();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Stats cleared')));
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _MusicTrackRow extends StatelessWidget {
  final MusicTrack track;
  final VoidCallback onTap;

  const _MusicTrackRow({required this.track, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            const _LeadingIcon(icon: Icons.queue_music_rounded),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${track.description} · ${track.artist}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary(theme.brightness),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              Icons.expand_more_rounded,
              color: AppTheme.textSecondary(theme.brightness),
            ),
          ],
        ),
      ),
    );
  }
}

class _MusicChoice extends StatelessWidget {
  final MusicTrack track;
  final bool selected;
  final VoidCallback onTap;

  const _MusicChoice({
    required this.track,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      selected: selected,
      radius: AppRadius.md,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : AppTheme.surfaceAlt(theme.brightness),
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.4)
                : AppTheme.border(theme.brightness),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected
                  ? theme.colorScheme.primary
                  : AppTheme.textSecondary(theme.brightness),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track.title, style: theme.textTheme.titleSmall),
                  Text(
                    '${track.description} · ${track.artist}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary(theme.brightness),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
        divided.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 60,
            color: AppTheme.border(brightness).withValues(alpha: 0.6),
          ),
        );
      }
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(children: divided),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  const _LeadingIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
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
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The whole row is one switch, for touch and for screen readers.
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              _LeadingIcon(icon: icon),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary(theme.brightness),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ExcludeFocus(
                child: Switch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.textSecondary(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(Icons.volume_down_rounded, size: 20, color: color),
          Expanded(
            child: Slider(
              value: value,
              onChanged: onChanged,
              semanticFormatterCallback: (v) =>
                  '$label ${(v * 100).round()} percent',
            ),
          ),
          Icon(Icons.volume_up_rounded, size: 20, color: color),
        ],
      ),
    );
  }
}

class _SelectRow<T> extends StatelessWidget {
  final IconData icon;
  final String title;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  const _SelectRow({
    required this.icon,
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
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          _LeadingIcon(icon: icon),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              borderRadius: BorderRadius.circular(AppRadius.md),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              icon: Icon(
                Icons.expand_more_rounded,
                color: theme.colorScheme.primary,
              ),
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
  final String title;
  final VoidCallback onTap;

  const _TapRow({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _LeadingIcon(icon: icon),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textSecondary(theme.brightness),
            ),
          ],
        ),
      ),
    );
  }
}

class _PalettePicker extends StatelessWidget {
  final AppPalette value;
  final ValueChanged<AppPalette> onChanged;

  const _PalettePicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final p in AppPalette.values)
          Expanded(
            child: Pressable(
              onTap: () => onChanged(p),
              selected: p == value,
              semanticLabel: '${p.label} colors',
              radius: AppRadius.md,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accent(theme.brightness),
                      ),
                      child: p == value
                          ? Icon(
                              Icons.check_rounded,
                              color: theme.colorScheme.onPrimary,
                            )
                          : null,
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      child: Text(
                        p.label,
                        maxLines: 1,
                        textScaler: MediaQuery.textScalerOf(
                          context,
                        ).clamp(maxScaleFactor: 1.15),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: p == value
                              ? FontWeight.w700
                              : FontWeight.w500,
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
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  static const _rows = [
    ('1–9', 'Enter a number'),
    ('Arrows', 'Move'),
    ('Del', 'Erase'),
    ('N', 'Notes on or off'),
    ('A', 'Fill in all notes'),
    ('H', 'Hint'),
    ('U / R', 'Undo / redo'),
    ('P', 'Pause or resume'),
    ('Esc', 'Close hint, pause, then leave'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final (key, action) in _rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  child: Text(
                    key,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(action, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
