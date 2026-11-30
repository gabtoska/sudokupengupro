import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/gradient_background.dart';
import '../widgets/penguin_logo.dart';
import '../theme/layout.dart';
import 'app_shell.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPage(
      icon: Icons.grid_view_rounded,
      color: AppColors.diffMedium,
      title: 'Welcome to\nSudoku Pingu Pro',
      description:
          'A clean, modern Sudoku experience with a friendly penguin companion. '
          'Solve puzzles across four difficulty levels.',
    ),
    _OnboardingPage(
      icon: Icons.edit_rounded,
      color: AppColors.diffEasy,
      title: 'Notes & Hints',
      description:
          'Pencil in candidates, or fill them all at once. Hints explain the '
          'next move, so you get better with every puzzle.',
    ),
    _OnboardingPage(
      icon: Icons.today_rounded,
      color: AppColors.diffHard,
      title: 'Daily Challenge',
      description:
          'A fresh puzzle every day. Build your streak, unlock achievements '
          'and catch up on any day from the calendar.',
    ),
    _OnboardingPage(
      icon: Icons.celebration_rounded,
      color: Color(0xFF6446D0),
      title: 'Have Fun!',
      description:
          'Enjoy smooth animations, haptic feedback, and a friendly penguin '
          'that celebrates every win with you. Ready to play?',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: reduceMotion(context)
            ? const Duration(milliseconds: 1)
            : AppDurations.medium,
        curve: AppCurves.emphasized,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    ref.read(settingsProvider.notifier).completeOnboarding();
    Navigator.of(
      context,
    ).pushReplacement(appRoute<void>(context, const AppShell()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _currentPage == _pages.length - 1;

    return GradientScaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (p) => setState(() => _currentPage = p),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                            vertical: AppSpacing.md,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (index == 0)
                                const PenguinLogo(size: 168, animated: true)
                              else
                                Container(
                                  width: 128,
                                  height: 128,
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.forColor(page.color),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.xxl,
                                    ),
                                    boxShadow: AppShadows.glow(page.color),
                                  ),
                                  child: Icon(
                                    page.icon,
                                    size: 60,
                                    color: Colors.white,
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.xxl),
                              Text(
                                page.title,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                page.description,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: AppTheme.textSecondary(
                                    theme.brightness,
                                  ),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.md,
                    AppSpacing.xxl,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (i) => AnimatedContainer(
                            duration: AppDurations.medium,
                            curve: AppCurves.smooth,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == i ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage == i
                                  ? theme.colorScheme.primary
                                  : AppTheme.border(theme.brightness),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          child: Text(isLast ? 'Get Started' : 'Next'),
                        ),
                      ),
                    ],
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

class _OnboardingPage {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}
