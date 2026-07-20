import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/action_buttons.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/number_pad.dart';
import '../widgets/sudoku_grid.dart';
import 'win_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _navigatedToWin = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final gameState = ref.read(gameProvider);
      if (gameState.status == GameStatus.playing) {
        setState(() {
          _elapsed = _elapsed + const Duration(seconds: 1);
        });
        ref.read(gameProvider.notifier).updateTimer(_elapsed);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);

    if (gameState.status == GameStatus.won && !_navigatedToWin) {
      _navigatedToWin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => WinScreen(
              elapsedTime: _elapsed,
              mistakes: gameState.mistakes,
              hintsUsed: gameState.hintsUsed,
              difficulty: gameState.puzzle.difficulty,
              isDailyChallenge: gameState.puzzle.isDailyChallenge,
            ),
          ),
        );
      });
    }

    final puzzle = gameState.puzzle;
    final selectedIndex = gameState.selectedIndex;

    final cellValues = puzzle.cells.map((c) => c.value).toList();
    final cellGiven = puzzle.cells.map((c) => c.isGiven).toList();
    final cellNotes = puzzle.cells.map((c) => c.notes).toList();
    final cellErrors = puzzle.cells.map((c) => c.isError).toList();

    final peerIndices = <int>{};
    final sameNumberIndices = <int>{};

    if (selectedIndex != null) {
      final selectedCell = puzzle.cells[selectedIndex];
      final row = selectedIndex ~/ 9;
      final col = selectedIndex % 9;
      final box = selectedCell.box;
      final selectedValue = selectedCell.value;

      for (int i = 0; i < 81; i++) {
        if (i == selectedIndex) continue;
        final cell = puzzle.cells[i];
        if (settings.highlightPeers) {
          if (cell.row == row || cell.col == col || cell.box == box) {
            peerIndices.add(i);
          }
        }
        if (settings.highlightSameNumbers && selectedValue != null) {
          if (cell.value == selectedValue) {
            sameNumberIndices.add(i);
          }
        }
      }
    }

    final remainingCounts = List.generate(9, (i) {
      final number = i + 1;
      final count = puzzle.cells.where((c) => c.value == number).length;
      return 9 - count;
    });

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (gameState.status == GameStatus.playing) {
          ref.read(gameProvider.notifier).updateTimer(_elapsed);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Close game',
          ),
          title: Text(
            puzzle.isDailyChallenge
                ? 'Daily Challenge'
                : puzzle.difficulty.label,
          ),
          actions: [
            if (settings.showTimer)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    _formatDuration(_elapsed),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontFeatures: [const FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: ConfettiOverlay(
            celebrate: gameState.completedRowColsBoxes.isNotEmpty,
            child: SingleChildScrollView(
              child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _StatusBar(
                    mistakes: gameState.mistakes,
                    mistakeLimit: settings.mistakeLimit,
                    moveCount: gameState.moveCount,
                    hintsRemaining: gameState.hintsRemaining,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SudokuGrid(
                    cellValues: cellValues,
                    cellGiven: cellGiven,
                    cellNotes: cellNotes,
                    cellErrors: cellErrors,
                    selectedIndex: selectedIndex,
                    peerIndices: peerIndices,
                    sameNumberIndices: sameNumberIndices,
                    invalidIndices: gameState.invalidCellIndices.toSet(),
                    completedIndices: gameState.completedRowColsBoxes.toSet(),
                    onCellTap: (index) {
                      ref.read(gameProvider.notifier).selectCell(index);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (gameState.status == GameStatus.lost)
                  _GameOverBanner(
                    onNewGame: () {
                      _navigatedToWin = false;
                      _elapsed = Duration.zero;
                      ref.read(gameProvider.notifier).newGame(puzzle.difficulty);
                    },
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ActionButtons(
                      notesMode: gameState.notesMode,
                      canUndo: gameState.canUndo,
                      canRedo: gameState.canRedo,
                      hintsRemaining: gameState.hintsRemaining,
                      hasSelection: selectedIndex != null,
                      onUndo: () =>
                          ref.read(gameProvider.notifier).undo(),
                      onRedo: () =>
                          ref.read(gameProvider.notifier).redo(),
                      onErase: () =>
                          ref.read(gameProvider.notifier).eraseCell(),
                      onNotes: () =>
                          ref.read(gameProvider.notifier).toggleNotesMode(),
                      onHint: () =>
                          ref.read(gameProvider.notifier).useHint(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: NumberPad(
                      remainingCounts: remainingCounts,
                      notesMode: gameState.notesMode,
                      onNumberTap: (number) {
                        ref.read(gameProvider.notifier).enterNumber(number);
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _StatusBar extends StatelessWidget {
  final int mistakes;
  final int mistakeLimit;
  final int moveCount;
  final int hintsRemaining;

  const _StatusBar({
    required this.mistakes,
    required this.mistakeLimit,
    required this.moveCount,
    required this.hintsRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatusItem(
          icon: Icons.error_outline,
          label: 'Mistakes',
          value: mistakeLimit > 0 ? '$mistakes / $mistakeLimit' : '$mistakes',
          color: mistakes > 0
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.onSurface.withValues(alpha:0.5),
        ),
        _StatusItem(
          icon: Icons.touch_app_outlined,
          label: 'Moves',
          value: '$moveCount',
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.5),
        ),
        _StatusItem(
          icon: Icons.lightbulb_outline,
          label: 'Hints',
          value: '$hintsRemaining',
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.5),
        ),
      ],
    );
  }
}

class _StatusItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatusItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
            ),
          ],
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha:0.4),
              ),
        ),
      ],
    );
  }
}

class _GameOverBanner extends StatelessWidget {
  final VoidCallback onNewGame;

  const _GameOverBanner({required this.onNewGame});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                Icons.sentiment_dissatisfied,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Too many mistakes!',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Don\'t worry, the penguin believes in you.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onNewGame,
                icon: const Icon(Icons.refresh),
                label: const Text('New Game'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
