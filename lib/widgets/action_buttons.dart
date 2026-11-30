import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class GameActionItem {
  final IconData icon;
  final String label;
  final String shortcut;
  final bool enabled;
  final bool active;
  final int? badge;
  final VoidCallback onTap;

  const GameActionItem({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.onTap,
    this.enabled = true,
    this.active = false,
    this.badge,
  });
}

/// The bar of game tools. Labels drop away when vertical space is tight.
class ActionButtons extends StatelessWidget {
  final List<GameActionItem> items;
  final bool showLabels;

  const ActionButtons({
    super.key,
    required this.items,
    required this.showLabels,
  });

  static double heightFor({required bool showLabels}) => showLabels ? 72 : 52;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      height: heightFor(showLabels: showLabels),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(brightness)),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Expanded(child: _button(context, item)),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, GameActionItem item) {
    final theme = Theme.of(context);
    final color = item.active
        ? theme.colorScheme.onPrimary
        : item.enabled
            ? theme.colorScheme.onSurface
            : AppTheme.textTertiary(theme.brightness).withValues(alpha: 0.6);
    return Tooltip(
      message: '${item.label} (${item.shortcut})',
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 500),
      child: Pressable(
        onTap: item.enabled ? item.onTap : null,
        radius: AppRadius.md,
        pressedScale: 0.92,
        selected: item.label == 'Notes' ? item.active : null,
        semanticLabel: item.badge == null
            ? item.label
            : '${item.label}, ${item.badge} left',
        child: AnimatedContainer(
          duration: AppDurations.fast,
          decoration: BoxDecoration(
            color: item.active
                ? theme.colorScheme.primary
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: item.badge != null,
                label: Text('${item.badge ?? ''}',
                    textScaler: TextScaler.noScaling),
                backgroundColor: const Color(0xFFFFC052),
                textColor: const Color(0xFF3A2500),
                child: Icon(item.icon, size: 24, color: color),
              ),
              if (showLabels) ...[
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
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
