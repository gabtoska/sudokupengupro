import 'package:flutter/material.dart';

import '../logic/hint_engine.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Explains the next logical move in place of the number pad, so the board
/// and its highlighted evidence stay visible.
class HintCard extends StatelessWidget {
  final SudokuHint hint;
  final VoidCallback onApply;
  final VoidCallback onDismiss;

  const HintCard({
    super.key,
    required this.hint,
    required this.onApply,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppTheme.surface(b),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.5)),
          boxShadow: AppShadows.card(b),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_rounded,
                    size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(hint.technique,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Flexible(
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    hint.explanation,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.35,
                      color: AppTheme.textSecondary(b),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                        padding: const EdgeInsets.all(AppSpacing.xs)),
                    onPressed: onDismiss,
                    child: const FittedBox(child: Text("I'll do it")),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(AppSpacing.xs)),
                    onPressed: onApply,
                    child: FittedBox(child: Text('Place ${hint.value}')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
