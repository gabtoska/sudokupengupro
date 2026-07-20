import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionButton(
          icon: Icons.undo,
          label: 'Undo',
          enabled: canUndo,
          onTap: onUndo,
          brightness: brightness,
        ),
        _ActionButton(
          icon: Icons.redo,
          label: 'Redo',
          enabled: canRedo,
          onTap: onRedo,
          brightness: brightness,
        ),
        _ActionButton(
          icon: Icons.backspace_outlined,
          label: 'Erase',
          enabled: hasSelection,
          onTap: onErase,
          brightness: brightness,
        ),
        _ActionButton(
          icon: notesMode ? Icons.edit : Icons.edit_outlined,
          label: 'Notes',
          enabled: true,
          active: notesMode,
          onTap: onNotes,
          brightness: brightness,
        ),
        _ActionButton(
          icon: Icons.lightbulb_outline,
          label: 'Hint ($hintsRemaining)',
          enabled: hintsRemaining > 0 && hasSelection,
          onTap: onHint,
          brightness: brightness,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final bool active;
  final VoidCallback onTap;
  final Brightness brightness;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    required this.brightness,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabledColor = theme.colorScheme.onSurface.withValues(alpha:0.3);
    final activeColor = theme.colorScheme.primary;

    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: active
                      ? activeColor.withValues(alpha:0.15)
                      : (brightness == Brightness.light
                          ? const Color(0xFFF0F4F8)
                          : const Color(0xFF252538)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: !enabled
                      ? disabledColor
                      : active
                          ? activeColor
                          : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: !enabled ? disabledColor : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
