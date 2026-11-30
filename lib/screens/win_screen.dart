import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_stats.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';
import '../widgets/achievement_tile.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import 'game_screen.dart';

/// Share text for a finished game; carries no personal data.
String shareText(GameStats s) {
  final what = s.isDailyChallenge
      ? 'the daily ${s.difficulty.label}'
      : 'a ${s.difficulty.label}';
  final how = s.isPerfect
      ? 'a perfect game'
      : '${plural(s.mistakes, 'mistake')}, ${plural(s.hintsUsed, 'hint')}';
  return '🐧 Sudoku Pingu Pro\n'
      'I solved $what puzzle in ${formatClock(s.timeElapsed)} ($how)';
}

class WinScreen extends ConsumerStatefulWidget {
  const WinScreen({super.key});

  @override
  ConsumerState<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends ConsumerState<WinScreen> {
  // Kept for this screen's lifetime: starting the next puzzle resets the game.
  late final WinResult _result;
  late final String _line;

  static const _lines = [
    'Waddle you do next, champ?',
    "Ice-cold logic. You're a natural!",
    'The penguin council is impressed.',
    'You slid through that one like a pro!',
    'Fish tacos all around. You earned it!',
    'Cooler than the other side of the pillow.',
  ];

  @override
  void initState() {
    super.initState();
    _result = ref.read(gameProvider).result!;
    _line = _lines[Random().nextInt(_lines.length)];
  }

  Future<void> _share() async {
    final text = shareText(_result.stats);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    try {
      final result = await SharePlus.instance.share(ShareParams(
        text: text,
        mailToFallbackEnabled: false,
        // Anchors the share sheet, which iPad requires.
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ));
      if (result.status != ShareResultStatus.unavailable) return;
    } catch (_) {
      // No share sheet here (common on desktop browsers): copy instead.
    }
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(
      const SnackBar(content: Text('Result copied to the clipboard')),
    );
  }

  void _next() {
    ref.read(gameProvider.notifier).newGame(_result.stats.difficulty);
    Navigator.of(context)
        .pushReplacement(appRoute<void>(context, const GameScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final s = _result.stats;
    final still = reduceMotion(context);

    final sections = <Widget>[
      const Center(
        child: ExcludeSemantics(
          child: PenguinLogo(size: 150, animated: true, expression: PenguinExpression.happy),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Semantics(
        header: true,
        child: Text(
          'Puzzle solved!',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineLarge,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        _line,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyLarge
            ?.copyWith(color: AppTheme.textSecondary(b)),
      ),
      const SizedBox(height: AppSpacing.md),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          _Tag(
            icon: s.isDailyChallenge
                ? Icons.today_rounded
                : Icons.signal_cellular_alt_rounded,
            text: s.isDailyChallenge
                ? 'Daily · ${s.difficulty.label}'
                : s.difficulty.label,
          ),
          if (_result.isNewBest)
            const _Tag(
                icon: Icons.emoji_events_rounded,
                text: 'New best time',
                strong: true),
          if (s.isPerfect)
            const _Tag(
                icon: Icons.auto_awesome_rounded,
                text: 'Perfect game',
                strong: true),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          Expanded(
            child: _Figure(
              label: 'Time',
              child: TweenAnimationBuilder<int>(
                tween: IntTween(
                    begin: still ? s.timeElapsed.inSeconds : 0,
                    end: s.timeElapsed.inSeconds),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) =>
                    _FigureText(formatClock(Duration(seconds: v))),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _Figure(label: 'Mistakes', child: _FigureText('${s.mistakes}')),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _Figure(label: 'Hints', child: _FigureText('${s.hintsUsed}')),
          ),
        ],
      ),
      if (_result.unlocked.isNotEmpty) ...[
        SectionTitle(
            _result.unlocked.length == 1 ? 'Unlocked' : 'Unlocked together'),
        for (final a in _result.unlocked)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AchievementTile(achievement: a),
          ),
      ],
      const SizedBox(height: AppSpacing.xl),
      ElevatedButton(
        onPressed: _next,
        child: Text('New ${s.difficulty.label} puzzle'),
      ),
      const SizedBox(height: AppSpacing.sm),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.ios_share_rounded, size: 20),
              label: const Text('Share'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.home_rounded, size: 20),
              label: const Text('Home'),
            ),
          ),
        ],
      ),
    ];

    return GradientScaffold(
      body: ConfettiOverlay(
        onStart: true,
        child: PageBody(
          maxWidth: 480,
          children: still
              ? sections
              : sections
                  .animate(interval: 40.ms)
                  .fadeIn(duration: 300.ms)
                  .moveY(begin: 18, curve: Curves.easeOutCubic),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool strong;

  const _Tag({required this.icon, required this.text, this.strong = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink =
        strong ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: strong
            ? theme.colorScheme.primary
            : theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: ink),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: ink, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final Widget child;

  const _Figure({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: Column(
          children: [
            FittedBox(child: child),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppTheme.textSecondary(theme.brightness)),
            ),
          ],
        ),
      ),
    );
  }
}

class _FigureText extends StatelessWidget {
  final String text;

  const _FigureText(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
}
