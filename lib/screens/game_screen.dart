import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/action_buttons.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/number_pad.dart';
import '../widgets/penguin_coach.dart';
import '../widgets/penguin_logo.dart';
import '../widgets/pressable.dart';
import '../widgets/sudoku_grid.dart';
import 'win_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _navigatedToWin = false;
  bool _appActive = true;
  String _message = "I'm cheering for you! Let's take it one square at a time.";
  PenguinMood _mood = PenguinMood.encouraging;
  int _cheerCount = 0;

  static const _cheers = [
    'Nice thinking! Every square is a little step forward.',
    "Happy flippers! You're making progress.",
    'Keep going. Small steps solve big puzzles!',
    "You've got this! Take your time and trust your logic.",
  ];
  static const _errorMessages = [
    'A little wobble is okay! Check the row, column, and box.',
    "Deep breath! Try another number. I'm still cheering for you.",
    'Mistakes help us learn. Use notes to explore your next move.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _elapsed = ref.read(gameProvider).elapsedTime;
    _startTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
  }

  void _say(String message, PenguinMood mood) {
    setState(() {
      _message = message;
      _mood = mood;
    });
  }

  void _reactToGame(GameState? previous, GameState next) {
    if (previous == null) return;
    if (previous.puzzle.createdAt != next.puzzle.createdAt ||
        next.moveCount < previous.moveCount) {
      _elapsed = next.elapsedTime;
      _cheerCount = 0;
      _say(
        "A fresh start! Let's take it one square at a time.",
        PenguinMood.encouraging,
      );
    } else if (next.status == GameStatus.lost &&
        previous.status != GameStatus.lost) {
      _say(
        "Every puzzle is practice. I'm ready to try again with you!",
        PenguinMood.gentle,
      );
    } else if (next.hintsUsed > previous.hintsUsed) {
      final cell = next.selectedCell!;
      final encouragement = switch (next.hintsUsed % 3) {
        1 => 'Now check what it unlocks!',
        2 => 'A little teamwork goes a long way!',
        _ => 'You can take it from here!',
      };
      _say(
        'Row ${cell.row + 1}, column ${cell.col + 1} is ${cell.value}. '
        '$encouragement',
        PenguinMood.thinking,
      );
    } else if (next.mistakes > previous.mistakes) {
      _say(
        _errorMessages[(next.mistakes - 1) % _errorMessages.length],
        PenguinMood.gentle,
      );
    } else if (next.notesMode != previous.notesMode) {
      _say(
        next.notesMode
            ? 'Pencil in the possibilities. Little notes, big ideas!'
            : 'Ready to place a number? Check its row, column, and box.',
        PenguinMood.thinking,
      );
    } else if (next.moveCount > previous.moveCount && !next.notesMode) {
      final cell = next.selectedCell;
      if (cell == null ||
          cell.value == null ||
          cell.isError ||
          next.invalidCellIndices.contains(cell.index)) {
        return;
      }
      if (next.completedRowColsBoxes.isNotEmpty) {
        _say(
          'A whole group complete! Give yourself a little flipper-five.',
          PenguinMood.celebrating,
        );
      } else {
        _say(_cheers[_cheerCount++ % _cheers.length], PenguinMood.celebrating);
      }
    }
  }

  void _requestHint() {
    final game = ref.read(gameProvider);
    if (game.status != GameStatus.playing) return;
    if (game.hintsRemaining <= 0) {
      _say(
        'No hints left, but you can do this! Look for a row with one gap.',
        PenguinMood.thinking,
      );
      return;
    }
    final cell = game.selectedCell;
    if (cell == null || cell.isGiven) {
      _say(
        'Tap an empty square or a number you entered, then ask me for a hint!',
        PenguinMood.thinking,
      );
      return;
    }
    if (cell.value == game.puzzle.solution[cell.row][cell.col]) {
      _say(
        'That square is already correct! Save your hint for another one.',
        PenguinMood.celebrating,
      );
      return;
    }
    ref.read(gameProvider.notifier).useHint();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final gameState = ref.read(gameProvider);
      if (_appActive && gameState.status == GameStatus.playing) {
        _elapsed = _elapsed + const Duration(seconds: 1);
        ref.read(gameProvider.notifier).updateTimer(_elapsed);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameProvider, _reactToGame);
    final gameState = ref.watch(gameProvider);
    final settings = ref.watch(settingsProvider);

    if (gameState.status == GameStatus.won && !_navigatedToWin) {
      _navigatedToWin = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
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

    final invalidIndices = gameState.invalidCellIndices.toSet();
    final completedIndices = <int>{};
    for (final group in gameState.completedRowColsBoxes) {
      for (final cell in puzzle.cells) {
        if ((group >= 100 && group < 200 && cell.row == group - 100) ||
            (group >= 200 && group < 300 && cell.col == group - 200) ||
            (group >= 300 && group < 400 && cell.box == group - 300)) {
          completedIndices.add(cell.index);
        }
      }
    }

    final remainingCounts = List.generate(9, (i) {
      final number = i + 1;
      final count = puzzle.cells
          .where(
            (c) =>
                c.value == number &&
                !c.isError &&
                !invalidIndices.contains(c.index),
          )
          .length;
      return 9 - count;
    });

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (gameState.status == GameStatus.playing) {
          ref.read(gameProvider.notifier).updateTimer(_elapsed);
        }
      },
      child: GradientScaffold(
        appBar: _buildAppBar(
          context,
          puzzle.isDailyChallenge ? 'Daily Challenge' : puzzle.difficulty.label,
          settings.showTimer ? _formatDuration(_elapsed) : null,
        ),
        body: SafeArea(
          child: ConfettiOverlay(
            celebrate: gameState.completedRowColsBoxes.isNotEmpty,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final boardWidth = wide
                    ? (constraints.maxHeight - 140).clamp(320.0, 520.0)
                    : (constraints.maxWidth - AppSpacing.md * 2).clamp(
                        0.0,
                        560.0,
                      );
                final contentWidth = wide
                    ? boardWidth + 320 + AppSpacing.xl
                    : boardWidth;
                final board = SudokuGrid(
                  cellValues: cellValues,
                  cellGiven: cellGiven,
                  cellNotes: cellNotes,
                  cellErrors: cellErrors,
                  selectedIndex: selectedIndex,
                  peerIndices: peerIndices,
                  sameNumberIndices: sameNumberIndices,
                  invalidIndices: invalidIndices,
                  completedIndices: completedIndices,
                  onCellTap: (index) {
                    ref.read(gameProvider.notifier).selectCell(index);
                  },
                );
                final controls = _buildControls(
                  gameState,
                  remainingCounts,
                  columns: wide ? 3 : 9,
                );
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: contentWidth,
                      child: Column(
                        children: [
                          PenguinCoach(
                            message: _message,
                            mood: _mood,
                            mistakes: gameState.mistakes,
                            mistakeLimit: settings.mistakeLimit,
                            moveCount: gameState.moveCount,
                            hintsRemaining: gameState.hintsRemaining,
                            onHint: gameState.status == GameStatus.playing
                                ? _requestHint
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (wide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(width: boardWidth, child: board),
                                const SizedBox(width: AppSpacing.xl),
                                Expanded(child: controls),
                              ],
                            )
                          else ...[
                            board,
                            const SizedBox(height: AppSpacing.lg),
                            controls,
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(
    GameState game,
    List<int> remainingCounts, {
    required int columns,
  }) {
    if (game.status == GameStatus.lost) {
      return _GameOverBanner(
        onNewGame: () {
          _navigatedToWin = false;
          _elapsed = Duration.zero;
          ref.read(gameProvider.notifier).newGame(game.puzzle.difficulty);
        },
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ActionButtons(
          notesMode: game.notesMode,
          canUndo: game.canUndo,
          canRedo: game.canRedo,
          hintsRemaining: game.hintsRemaining,
          hasSelection:
              game.selectedCell != null && !game.selectedCell!.isGiven,
          onUndo: () => ref.read(gameProvider.notifier).undo(),
          onRedo: () => ref.read(gameProvider.notifier).redo(),
          onErase: () => ref.read(gameProvider.notifier).eraseCell(),
          onNotes: () => ref.read(gameProvider.notifier).toggleNotesMode(),
          onHint: _requestHint,
        ),
        const SizedBox(height: AppSpacing.md),
        NumberPad(
          columns: columns,
          remainingCounts: remainingCounts,
          notesMode: game.notesMode,
          onNumberTap: (number) =>
              ref.read(gameProvider.notifier).enterNumber(number),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    String title,
    String? time,
  ) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return AppBar(
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.md),
        child: Pressable(
          onTap: () => Navigator.of(context).pop(),
          pressedScale: 0.88,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.surface(brightness),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border(brightness), width: 1),
              boxShadow: AppShadows.soft(brightness),
            ),
            child: const Icon(Icons.close_rounded, size: 22),
          ),
        ),
      ),
      title: Text(title),
      actions: [
        if (time != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surface(brightness),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: AppTheme.border(brightness),
                  width: 1,
                ),
                boxShadow: AppShadows.soft(brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 15,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    time,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _GameOverBanner extends StatelessWidget {
  final VoidCallback onNewGame;

  const _GameOverBanner({required this.onNewGame});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const PenguinLogo(
            size: 72,
            backdrop: false,
            expression: PenguinExpression.sad,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'A fresh start awaits',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Don't worry. Pengu believes in you!",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary(theme.brightness),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onNewGame,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('New Game'),
            ),
          ),
        ],
      ),
    );
  }
}
