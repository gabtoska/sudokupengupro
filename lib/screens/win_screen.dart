import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import '../widgets/confetti_overlay.dart';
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

class _WinScreenState extends State<WinScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (_) => false,
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: ConfettiOverlay(
            celebrate: true,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const PenguinLogo(size: 160, animated: true, happy: true),
                      const SizedBox(height: 24),
                      Text(
                        'Puzzle Solved!',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.isDailyChallenge
                            ? 'Daily Challenge Complete!'
                            : '${widget.difficulty.label} Complete',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.6),
                            ),
                      ),
                      const SizedBox(height: 32),
                      _StatRow(
                        icon: Icons.timer,
                        label: 'Time',
                        value: _formatDuration(widget.elapsedTime),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      _StatRow(
                        icon: Icons.error_outline,
                        label: 'Mistakes',
                        value: '${widget.mistakes}',
                        color: widget.mistakes == 0
                            ? const Color(0xFF5FC9A8)
                            : Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      _StatRow(
                        icon: Icons.lightbulb_outline,
                        label: 'Hints Used',
                        value: '${widget.hintsUsed}',
                        color: const Color(0xFFF5A623),
                      ),
                      const SizedBox(height: 32),
                      if (widget.mistakes == 0 && widget.hintsUsed == 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5FC9A8).withValues(alpha:0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFF5A623),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Perfect Game!',
                                style:
                                    Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF5FC9A8),
                                        ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const HomeScreen()),
                            (_) => false,
                          ),
                          child: const Text('Back to Home'),
                        ),
                      ),
                      const SizedBox(height: 24),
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

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m}m ${s}s';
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
