import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/streaks.dart';
import '../models/difficulty.dart';
import '../providers/game_provider.dart';
import '../theme/layout.dart';
import 'game_screen.dart';

void _open(BuildContext context) => Navigator.of(context)
    .push(appRoute<void>(context, const GameScreen()));

void continueGame(BuildContext context, WidgetRef ref) {
  if (ref.read(gameProvider.notifier).loadSavedGame()) _open(context);
}

Future<void> playDifficulty(
    BuildContext context, WidgetRef ref, Difficulty difficulty) async {
  final game = ref.read(gameProvider.notifier);
  if (!await _mayReplace(context, ref) || !context.mounted) return;
  game.newGame(difficulty);
  _open(context);
}

/// Opens the daily puzzle for [date], resuming it if it is already underway.
Future<void> playDaily(
    BuildContext context, WidgetRef ref, DateTime date) async {
  final saved = ref.read(savedGameProvider)?.puzzle;
  final savedDay = saved?.dailyDate;
  if (saved != null &&
      saved.isDailyChallenge &&
      savedDay != null &&
      dateKey(savedDay) == dateKey(date)) {
    continueGame(context, ref);
    return;
  }
  final game = ref.read(gameProvider.notifier);
  if (!await _mayReplace(context, ref) || !context.mounted) return;
  game.newDaily(date);
  _open(context);
}

/// There is one save slot, so starting over asks before discarding progress.
Future<bool> _mayReplace(BuildContext context, WidgetRef ref) async {
  final saved = ref.read(savedGameProvider);
  if (saved == null || saved.puzzle.progress == 0) return true;
  final percent = (saved.puzzle.progress * 100).floor();
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Replace your current game?'),
      content: Text(
        'Your ${saved.puzzle.difficulty.label} game is $percent% done. '
        'Starting a new one discards it.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep playing it'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Start new'),
        ),
      ],
    ),
  );
  return answer ?? false;
}
