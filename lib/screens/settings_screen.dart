import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/difficulty.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            _SectionHeader(title: 'Appearance'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Switch between light and dark themes'),
                    value: settings.isDarkMode,
                    onChanged: (_) => settingsNotifier.toggleDarkMode(),
                    secondary: Icon(
                      settings.isDarkMode
                          ? Icons.dark_mode
                          : Icons.light_mode,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(title: 'Audio'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Sound Effects'),
                    subtitle: const Text('Tap, success, and error sounds'),
                    value: settings.soundEnabled,
                    onChanged: (_) => settingsNotifier.toggleSound(),
                    secondary: const Icon(Icons.volume_up),
                  ),
                  if (settings.soundEnabled)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.volume_down, size: 20),
                          Expanded(
                            child: Slider(
                              value: settings.soundVolume,
                              onChanged: (v) => settingsNotifier.setSoundVolume(v),
                            ),
                          ),
                          const Icon(Icons.volume_up, size: 20),
                        ],
                      ),
                    ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Background Music'),
                    subtitle: const Text('Calm lo-fi ambient loop'),
                    value: settings.musicEnabled,
                    onChanged: (_) => settingsNotifier.toggleMusic(),
                    secondary: const Icon(Icons.music_note),
                  ),
                  if (settings.musicEnabled)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.volume_down, size: 20),
                          Expanded(
                            child: Slider(
                              value: settings.musicVolume,
                              onChanged: (v) => settingsNotifier.setMusicVolume(v),
                            ),
                          ),
                          const Icon(Icons.volume_up, size: 20),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(title: 'Gameplay'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Haptic Feedback'),
                    subtitle: const Text('Vibration on interactions'),
                    value: settings.hapticsEnabled,
                    onChanged: (_) => settingsNotifier.toggleHaptics(),
                    secondary: const Icon(Icons.vibration),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Highlight Same Numbers'),
                    subtitle: const Text('Highlight cells with the same number'),
                    value: settings.highlightSameNumbers,
                    onChanged: (_) => settingsNotifier.toggleHighlightSameNumbers(),
                    secondary: const Icon(Icons.filter_1),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Highlight Peers'),
                    subtitle: const Text('Highlight row, column, and box'),
                    value: settings.highlightPeers,
                    onChanged: (_) => settingsNotifier.toggleHighlightPeers(),
                    secondary: const Icon(Icons.grid_on),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Show Timer'),
                    subtitle: const Text('Display elapsed time during game'),
                    value: settings.showTimer,
                    onChanged: (_) => settingsNotifier.toggleShowTimer(),
                    secondary: const Icon(Icons.timer),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Auto-Validate'),
                    subtitle: const Text('Check entries against solution'),
                    value: settings.autoValidate,
                    onChanged: (_) => settingsNotifier.toggleAutoValidate(),
                    secondary: const Icon(Icons.check_circle_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(title: 'Defaults'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.tune),
                    title: const Text('Default Difficulty'),
                    trailing: DropdownButton<Difficulty>(
                      value: settings.defaultDifficulty,
                      items: Difficulty.values
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d.label),
                              ))
                          .toList(),
                      onChanged: (d) {
                        if (d != null) settingsNotifier.setDefaultDifficulty(d);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: const Text('Mistake Limit'),
                    trailing: DropdownButton<int>(
                      value: settings.mistakeLimit,
                      items: [0, 1, 3, 5, 10]
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m == 0 ? 'Off' : '$m'),
                              ))
                          .toList(),
                      onChanged: (m) {
                        if (m != null) settingsNotifier.setMistakeLimit(m);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(title: 'Data'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(
                      'Clear All Stats',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    onTap: () => _showClearStatsDialog(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Sudoku Pengu Pro v1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.4),
                    ),
              ),
            ),
            const SizedBox(height: 16),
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
          'This will permanently delete all your game history, '
          'best times, and streak data. This cannot be undone.',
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

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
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
}
