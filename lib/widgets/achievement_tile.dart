import 'package:flutter/material.dart';

import '../logic/achievements.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class AchievementTile extends StatelessWidget {
  final Achievement achievement;

  const AchievementTile({super.key, required this.achievement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final a = achievement;
    return Semantics(
      label: '${a.title}. ${a.description}. '
          '${a.unlocked ? 'Unlocked' : '${a.progress} of ${a.goal}'}',
      excludeSemantics: true,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 46,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: a.fraction,
                    strokeWidth: 3,
                    backgroundColor: AppTheme.border(b),
                  ),
                  Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: a.unlocked
                            ? theme.colorScheme.primary
                            : AppTheme.surfaceAlt(b),
                      ),
                      child: Icon(
                        a.unlocked ? a.icon : Icons.lock_rounded,
                        size: 19,
                        color: a.unlocked
                            ? theme.colorScheme.onPrimary
                            : AppTheme.textTertiary(b),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    a.unlocked || a.goal == 1
                        ? a.description
                        : '${a.description} (${a.progress}/${a.goal})',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: AppTheme.textSecondary(b)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
