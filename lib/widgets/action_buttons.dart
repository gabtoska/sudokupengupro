import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

/// The floating game controls: undo, redo, erase, notes and hint. Rendered as
/// a single elevated bar with spring-pressed, badge-aware icon buttons.
class ActionButtons extends StatelessWidget {
  final bool notesMode;
  final bool canUndo;
  final bool canRedo;
  final int hintsRemaining;
  final bool hasSelection;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onErase;
  final VoidCallback onNotes;
  final VoidCallback onHint;

  const ActionButtons({
    super.key,
    required this.notesMode,
    required this.canUndo,
    required this.canRedo,
    required this.hintsRemaining,
    required this.hasSelection,
    required this.onUndo,
    required this.onRedo,
    required this.onErase,
    required this.onNotes,
    required this.onHint,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _ActionButton(
            icon: Icons.undo_rounded,
            label: 'Undo',
            enabled: canUndo,
            onTap: onUndo,
          ),
          _ActionButton(
            icon: Icons.redo_rounded,
            label: 'Redo',
            enabled: canRedo,
            onTap: onRedo,
          ),
          _ActionButton(
            icon: Icons.backspace_outlined,
            label: 'Erase',
            enabled: hasSelection,
            onTap: onErase,
          ),
          _ActionButton(
            icon: notesMode ? Icons.edit_rounded : Icons.edit_outlined,
            label: 'Notes',
            enabled: true,
            active: notesMode,
            onTap: onNotes,
          ),
          _ActionButton(
            icon: Icons.lightbulb_outline_rounded,
            label: 'Hint',
            badge: '$hintsRemaining',
            enabled: true,
            onTap: onHint,
          ),
        ].map((button) => Expanded(child: button)).toList(),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final bool active;
  final String? badge;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.active = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final accent = theme.colorScheme.primary;
    final disabledColor = AppTheme.textTertiary(brightness);

    final Color iconColor = !enabled
        ? disabledColor
        : active
        ? Colors.white
        : theme.colorScheme.onSurface;

    return Semantics(
      label: badge != null ? '$label, $badge remaining' : label,
      button: true,
      enabled: enabled,
      child: Pressable(
        onTap: enabled ? onTap : null,
        enabled: enabled,
        pressedScale: 0.9,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: AppDurations.fast,
                  curve: AppCurves.smooth,
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: active ? accent : AppTheme.surfaceAlt(brightness),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: active
                          ? Colors.transparent
                          : AppTheme.border(brightness),
                      width: 1,
                    ),
                    boxShadow: active ? AppShadows.glow(accent) : null,
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),
                if (badge != null)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: BoxDecoration(
                        color: enabled ? AppColors.brandAmber : disabledColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.surface(brightness),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        badge!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: !enabled ? disabledColor : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
