import 'dart:math';

import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/penguin_logo.dart';
import 'home_screen.dart';

class WinScreen extends StatefulWidget {
  final Duration elapsedTime;
  final int mistakes;
  final int hintsUsed;
  final Difficulty difficulty;
  final bool isDailyChallenge;

  const WinScreen({
    super.key,
    required this.elapsedTime,
    required this.mistakes,
    required this.hintsUsed,
    required this.difficulty,
    this.isDailyChallenge = false,
  });

  @override
  State<WinScreen> createState() => _WinScreenState();
}

const _penguinMessages = [
  'Waddle you do next, champ?',
  'Ice-cold logic. You\'re a natural!',
  'The penguin council is impressed.',
  'You slid through that one like a pro!',
  'Fish tacos all around — you earned it!',
  'Cooler than the other side of the pillow.',
];

class _WinScreenState extends State<WinScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: AppDurations.slow,
    vsync: this,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _slide = Tween<double>(
    begin: 24,
    end: 0,
  ).animate(CurvedAnimation(parent: _controller, curve: AppCurves.smooth));

  late final String _penguinMessage;

  @override
  void initState() {
    super.initState();
    _penguinMessage =
        _penguinMessages[Random().nextInt(_penguinMessages.length)];
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final perfect = widget.mistakes == 0 && widget.hintsUsed == 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: GradientScaffold(
        body: SafeArea(
          child: ConfettiOverlay(
            celebrate: true,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => Opacity(
                    opacity: _fade.value,
                    child: Transform.translate(
                      offset: Offset(0, _slide.value),
                      child: child,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const PenguinLogo(
                        size: 168,
                        animated: true,
                        expression: PenguinExpression.happy,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Puzzle Solved!',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontSize: 32,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        widget.isDailyChallenge
                            ? 'Daily Challenge complete'
                            : '${widget.difficulty.label} complete',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary(theme.brightness),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _PenguinBubble(message: _penguinMessage),
                      const SizedBox(height: AppSpacing.xl),
                      _StatRow(
                        icon: Icons.timer_outlined,
                        label: 'Time',
                        value: _formatDuration(widget.elapsedTime),
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _StatRow(
                        icon: Icons.favorite_rounded,
                        label: 'Mistakes',
                        value: '${widget.mistakes}',
                        color: widget.mistakes == 0
                            ? AppColors.brandMint
                            : theme.colorScheme.error,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _StatRow(
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'Hints Used',
                        value: '${widget.hintsUsed}',
                        color: AppColors.brandAmber,
                      ),
                      if (perfect) ...[
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGradients.forColor(
                              AppColors.brandMint,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            boxShadow: AppShadows.glow(AppColors.brandMint),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Perfect Game!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _goHome,
                          child: const Text('Back to Home'),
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

  String _formatDuration(Duration d) => '${d.inMinutes}m ${d.inSeconds % 60}s';
}

class _PenguinBubble extends StatelessWidget {
  final String message;

  const _PenguinBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Text(
        message,
        style: theme.textTheme.titleMedium?.copyWith(
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
