import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// A tactile tap wrapper that gives any child a subtle spring "press" — it
/// scales down while held and springs back on release. This is the core
/// micro-interaction reused across buttons, cards and keys for an iOS feel.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enabled;
  final HitTestBehavior behavior;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.press,
    reverseDuration: AppDurations.fast,
    lowerBound: 0,
    upperBound: 1,
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: widget.pressedScale,
  ).animate(CurvedAnimation(parent: _controller, curve: AppCurves.press));

  void _setPressed(bool pressed) {
    if (!widget.enabled) return;
    if (pressed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.enabled && widget.onTap != null;
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: active ? (_) => _setPressed(true) : null,
      onTapUp: active ? (_) => _setPressed(false) : null,
      onTapCancel: active ? () => _setPressed(false) : null,
      onTap: active ? widget.onTap : null,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// A circular, softly elevated icon button — the standard app-bar control.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final double size;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final button = Pressable(
      onTap: onTap,
      pressedScale: 0.88,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppTheme.surface(brightness),
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.border(brightness), width: 1),
          boxShadow: AppShadows.soft(brightness),
        ),
        child: Icon(icon, size: 22),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// A premium surface container: rounded, softly shadowed, hairline-bordered.
/// The building block for every card in the app.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final double radius;
  final List<BoxShadow>? shadow;
  final Border? border;
  final double pressedScale;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.color,
    this.gradient,
    this.radius = AppRadius.lg,
    this.shadow,
    this.border,
    this.pressedScale = 0.98,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final resolvedBorder = border ??
        Border.all(color: AppTheme.border(brightness), width: 1);

    final content = AnimatedContainer(
      duration: AppDurations.medium,
      curve: AppCurves.smooth,
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null
            ? (color ?? AppTheme.surface(brightness))
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null ? resolvedBorder : null,
        boxShadow: shadow ?? AppShadows.card(brightness),
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Pressable(
      onTap: onTap,
      pressedScale: pressedScale,
      child: content,
    );
  }
}
