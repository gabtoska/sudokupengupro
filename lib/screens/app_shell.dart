import 'dart:ui';

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../widgets/gradient_background.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import 'daily_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

/// Lets a tab send the player to another tab.
class ShellScope extends InheritedWidget {
  final ValueChanged<int> goTo;

  const ShellScope({super.key, required this.goTo, required super.child});

  static ShellScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope old) => false;
}

typedef _Destination = ({IconData icon, IconData active, String label});

const List<_Destination> _destinations = [
  (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded, label: 'Play'),
  (icon: Icons.today_outlined, active: Icons.today_rounded, label: 'Daily'),
  (icon: Icons.insights_outlined, active: Icons.insights_rounded, label: 'Stats'),
  (icon: Icons.tune_outlined, active: Icons.tune_rounded, label: 'Settings'),
];

/// The app's frame: a floating glass bar on narrow windows, a side rail on
/// wide ones.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    DailyScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final rail = AppLayout.useRail(context);
    final page = PageTransitionSwitcher(
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 280),
      // Pages fill the space, so titles stay put from tab to tab.
      layoutBuilder: (entries) =>
          Stack(fit: StackFit.expand, children: entries),
      transitionBuilder: (child, animation, secondary) =>
          FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondary,
        fillColor: Colors.transparent,
        child: child,
      ),
      child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
    );

    return ShellScope(
      goTo: _goTo,
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _goTo(0);
        },
        child: GradientScaffold(
          extendBody: true,
          bottomNavigationBar:
              rail ? null : _GlassBar(index: _index, onTap: _goTo),
          body: rail
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Rail(index: _index, onTap: _goTo),
                    Expanded(child: page),
                  ],
                )
              : page,
        ),
      ),
    );
  }
}

class _GlassBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _GlassBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              boxShadow: AppShadows.floating(b),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              // The app's only backdrop blur: it is the costliest effect here.
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.surface(b).withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(AppRadius.xxl),
                    border: Border.all(color: AppTheme.border(b)),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        Expanded(
                          child: _NavItem(
                            destination: _destinations[i],
                            selected: i == index,
                            onTap: () => onTap(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _Rail({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final roomy = MediaQuery.sizeOf(context).height >= 480;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface(b),
        border: Border(right: BorderSide(color: AppTheme.border(b))),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 96,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.md, horizontal: AppSpacing.xs),
            child: Column(
              children: [
                if (roomy) ...[
                  const ExcludeSemantics(child: PenguinLogo(size: 60)),
                  const SizedBox(height: AppSpacing.xl),
                ],
                for (var i = 0; i < _destinations.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: _NavItem(
                      destination: _destinations[i],
                      selected: i == index,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : AppTheme.textSecondary(theme.brightness);
    return Pressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: destination.label,
      radius: 28,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        curve: AppCurves.smooth,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? destination.active : destination.icon,
                size: 24, color: color),
            const SizedBox(height: 2),
            Text(
              destination.label,
              maxLines: 1,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.2),
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
