import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/action_buttons.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/number_pad.dart';
import '../widgets/penguin_face.dart';
import '../widgets/pressable.dart';
import '../widgets/sudoku_grid.dart';
import 'win_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  Timer? _timer;
  Timer? _motivationalTimer;
  Timer? _messageTimer;
  Duration _elapsed = Duration.zero;
  bool _navigatedToWin = false;
  String? _penguinMessage;
  int _lastMoveCount = 0;
  int _lastMistakes = 0;
  int _lastHints = 0;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _startTimer();
    _startMotivationalTimer();
    // Penguin reactions are driven by provider changes. didUpdateWidget never
    // fires for these (the parent doesn't rebuild GameScreen), so the message
    // detection never ran at all.
    final initial = ref.read(gameProvider);
    _lastMistakes = initial.mistakes;
    _lastHints = initial.hintsUsed;
    _lastMoveCount = initial.moveCount;
    ref.listenManual(gameProvider, (previous, next) {
      if (mounted) _checkGameStateChanges(next);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final audio = ref.read(audioServiceProvider);
      if (audio.musicEnabled) {
        audio.playBackgroundMusic();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final gameState = ref.read(gameProvider);
      if (gameState.status == GameStatus.playing) {
        setState(() {
          _elapsed = _elapsed + const Duration(seconds: 1);
        });
        ref.read(gameProvider.notifier).updateTimer(_elapsed);
      }
    });
  }

  void _startMotivationalTimer() {
    _motivationalTimer?.cancel();
    _motivationalTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (!mounted) return;
      final gameState = ref.read(gameProvider);
      if (gameState.status == GameStatus.playing) {
        _showMessage(_getMotivationalMessage());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _motivationalTimer?.cancel();
    _messageTimer?.cancel();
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
      child: GradientScaffold(
        appBar: _buildAppBar(context, puzzle.isDailyChallenge
            ? 'Daily Challenge'
            : puzzle.difficulty.label,
            settings.showTimer ? _formatDuration(_elapsed) : null),
        body: SafeArea(
          child: ConfettiOverlay(
            celebrate: gameState.completedRowColsBoxes.isNotEmpty,
            trigger: gameState.moveCount,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
              child: Column(
                children: [
                  _StatusBar(
                    mistakes: gameState.mistakes,
                    mistakeLimit: settings.mistakeLimit,
                    moveCount: gameState.moveCount,
                    hintsRemaining: gameState.hintsRemaining,
                    mood: _getPenguinMood(gameState),
                    message: _penguinMessage,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SudokuGrid(
                    cellValues: cellValues,
                    cellGiven: cellGiven,
                    cellNotes: cellNotes,
                    cellErrors: cellErrors,
                    selectedIndex: selectedIndex,
                    peerIndices: peerIndices,
                    sameNumberIndices: sameNumberIndices,
                    invalidIndices: gameState.invalidCellIndices.toSet(),
                    completedIndices:
                        gameState.completedRowColsBoxes.toSet(),
                    onCellTap: (index) {
                      ref.read(gameProvider.notifier).selectCell(index);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (gameState.status == GameStatus.lost)
                    _GameOverBanner(
                      onNewGame: () {
                        setState(() {
                          _navigatedToWin = false;
                          _elapsed = Duration.zero;
                          _penguinMessage = null;
                          _lastMoveCount = 0;
                          _lastMistakes = 0;
                          _lastHints = 0;
                        });
                        ref
                            .read(gameProvider.notifier)
                            .newGame(puzzle.difficulty);
                      },
                    )
                  else ...[
                    ActionButtons(
                      notesMode: gameState.notesMode,
                      canUndo: gameState.canUndo,
                      canRedo: gameState.canRedo,
                      hintsRemaining: gameState.hintsRemaining,
                      hasSelection: selectedIndex != null,
                      onUndo: () => ref.read(gameProvider.notifier).undo(),
                      onRedo: () => ref.read(gameProvider.notifier).redo(),
                      onErase: () =>
                          ref.read(gameProvider.notifier).eraseCell(),
                      onNotes: () =>
                          ref.read(gameProvider.notifier).toggleNotesMode(),
                      onHint: () => ref.read(gameProvider.notifier).useHint(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NumberPad(
                      remainingCounts: remainingCounts,
                      notesMode: gameState.notesMode,
                      onNumberTap: (number) {
                        ref.read(gameProvider.notifier).enterNumber(number);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, String title, String? time) {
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
              border:
                  Border.all(color: AppTheme.border(brightness), width: 1),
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
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surface(brightness),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border:
                    Border.all(color: AppTheme.border(brightness), width: 1),
                boxShadow: AppShadows.soft(brightness),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined,
                      size: 15, color: theme.colorScheme.primary),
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

  void _checkGameStateChanges(GameState gameState) {
    bool shouldUpdate = false;
    String? newMessage;

    // Detect mistake
    if (gameState.mistakes > _lastMistakes) {
      newMessage = _getMistakeMessage();
      _lastMistakes = gameState.mistakes;
      shouldUpdate = true;
    }
    // Detect hint used
    else if (gameState.hintsUsed > _lastHints) {
      newMessage = _getHintMessage();
      _lastHints = gameState.hintsUsed;
      shouldUpdate = true;
    }
    // Detect completion
    else if (gameState.completedRowColsBoxes.isNotEmpty && gameState.moveCount > _lastMoveCount) {
      newMessage = _getCompletionMessage();
      shouldUpdate = true;
    }
    
    _lastMoveCount = gameState.moveCount;

    if (shouldUpdate && mounted) {
      _showMessage(newMessage);
    }
  }

  /// Shows a message for a few seconds, then clears it.
  /// Clears first so repeating the same string still re-triggers the bubble
  /// animation (PenguinFace only reacts when the message value changes).
  void _showMessage(String? message) {
    _messageTimer?.cancel();
    if (_penguinMessage != null) {
      setState(() => _penguinMessage = null);
    }
    setState(() => _penguinMessage = message);
    if (message == null) return;
    _messageTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _penguinMessage = null);
    });
  }

  String _getMotivationalMessage() {
    final messages = [
      'You can do it!',
      'I believe in you!',
      'Keep going!',
      'You\'re doing great!',
      'Almost there!',
      'Stay focused!',
      'You got this!',
    ];
    return messages[_random.nextInt(messages.length)];
  }

  String _getMistakeMessage() {
    final messages = [
      'Oops!',
      'Hehe 😅',
      'Try again!',
      'No worries!',
      'It happens!',
    ];
    return messages[_random.nextInt(messages.length)];
  }

  String _getHintMessage() {
    final messages = [
      'Here\'s a hint!',
      'Here you go!',
      'This might help!',
      'Let me help!',
    ];
    return messages[_random.nextInt(messages.length)];
  }

  String _getCompletionMessage() {
    final messages = [
      'Nice!',
      'Great job!',
      'Awesome!',
      'Well done!',
      'Perfect!',
    ];
    return messages[_random.nextInt(messages.length)];
  }

  PenguinMood _getPenguinMood(GameState gameState) {
    if (gameState.status == GameStatus.lost) {
      return PenguinMood.crying;
    }
    if (gameState.mistakes > _lastMistakes) {
      return PenguinMood.sad;
    }
    if (gameState.completedRowColsBoxes.isNotEmpty) {
      return PenguinMood.happy;
    }
    return PenguinMood.neutral;
  }
}

class _StatusBar extends StatelessWidget {
  final int mistakes;
  final int mistakeLimit;
  final int moveCount;
  final int hintsRemaining;
  final PenguinMood mood;
  final String? message;

  const _StatusBar({
    required this.mistakes,
    required this.mistakeLimit,
    required this.moveCount,
    required this.hintsRemaining,
    required this.mood,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The penguin's bubble floats in the Overlay, so the chips always keep
    // their place whether or not it is talking.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PenguinFace(mood: mood, message: message, size: 64),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.favorite_rounded,
            value: mistakeLimit > 0 ? '$mistakes/$mistakeLimit' : '$mistakes',
            label: 'Mistakes',
            accent: mistakes > 0 ? theme.colorScheme.error : null,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.touch_app_rounded,
            value: '$moveCount',
            label: 'Moves',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.lightbulb_rounded,
            value: '$hintsRemaining',
            label: 'Hints',
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? accent;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final color = accent ?? AppTheme.textSecondary(brightness);
    return Container(
      padding:
          const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface(brightness),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.border(brightness), width: 1),
        boxShadow: AppShadows.soft(brightness),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppTheme.textTertiary(brightness),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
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
          Icon(Icons.sentiment_dissatisfied_rounded,
              size: 48, color: theme.colorScheme.error),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Too many mistakes!',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Don't worry — the penguin believes in you.",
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
