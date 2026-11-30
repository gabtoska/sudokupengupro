import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';

/// The tap target behind every custom control. Adds a spring press, a hover
/// state, a keyboard focus ring, and button semantics.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enabled;

  /// Corner radius of the focus ring; match the child's shape.
  final double radius;

  /// Announced instead of the child's own text when given.
  final String? semanticLabel;
  final bool? selected;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.enabled = true,
    this.radius = AppRadius.lg,
    this.semanticLabel,
    this.selected,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _active => widget.enabled && widget.onTap != null;

  void _set(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final still = reduceMotion(context);
    return Semantics(
      button: true,
      enabled: _active,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: _active ? widget.onTap : null,
      child: FocusableActionDetector(
        enabled: _active,
        mouseCursor:
            _active ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => _set(() => _focused = v),
        onShowHoverHighlight: (v) => _set(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap?.call(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _active ? (_) => _set(() => _pressed = true) : null,
          onTapUp: _active ? (_) => _set(() => _pressed = false) : null,
          onTapCancel: _active ? () => _set(() => _pressed = false) : null,
          onTap: _active ? widget.onTap : null,
          child: AnimatedScale(
            scale: still
                ? 1
                : _pressed
                    ? widget.pressedScale
                    : (_hovered && _active ? 1.012 : 1),
            duration: still ? Duration.zero : AppDurations.press,
            curve: AppCurves.press,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                color: _hovered && _active
                    ? accent.withValues(alpha: 0.05)
                    : Colors.transparent,
                border: Border.all(
                  width: 2.5,
                  color: _focused ? accent : Colors.transparent,
                ),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular, softly elevated icon button — the standard app-bar control.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double size;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.88,
        radius: AppRadius.pill,
        semanticLabel: tooltip,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.surface(brightness),
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.border(brightness)),
            boxShadow: AppShadows.soft(brightness),
          ),
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}

/// The surface every card in the app is built on.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final double radius;
  final String? semanticLabel;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.gradient,
    this.borderColor,
    this.radius = AppRadius.lg,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? AppTheme.surface(brightness) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null
            ? Border.all(color: borderColor ?? AppTheme.border(brightness))
            : null,
        boxShadow: AppShadows.soft(brightness),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      radius: radius,
      semanticLabel: semanticLabel,
      child: content,
    );
  }
}

/// Heading above a group of content.
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          left: 4, top: AppSpacing.xl, bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
