import '../logic/achievements.dart';
import '../logic/hint_engine.dart';
import 'game_stats.dart';
import 'sudoku_cell.dart';
import 'sudoku_puzzle.dart';

enum GameStatus { playing, paused, won, lost }

/// What a win earned, shown on the win screen.
class WinResult {
  final GameStats stats;
  final bool isNewBest;
  final List<Achievement> unlocked;

  const WinResult({
    required this.stats,
    required this.isNewBest,
    required this.unlocked,
  });
}

/// One undoable step, stored as before/after snapshots of every cell it
/// touched. Restoring snapshots can't leave a cell half-changed.
class GameAction {
  final Map<int, SudokuCell> before;
  final Map<int, SudokuCell> after;

  const GameAction(this.before, this.after);

  int get focusIndex => after.keys.first;
}

class GameState {
  final SudokuPuzzle puzzle;
  final int? selectedIndex;

  /// The digit being placed in digit-first mode.
  final int? activeDigit;
  final bool notesMode;
  final int mistakes;
  final int moveCount;
  final int hintsRemaining;
  final int hintsUsed;
  final GameStatus status;
  final Set<int> invalidCells;

  /// Cells of the units finished by the latest move.
  final Set<int> completedCells;

  /// Increments whenever a unit is finished, to trigger celebrations.
  final int completionTick;
  final SudokuHint? hint;
  final WinResult? result;
  final List<GameAction> undoStack;
  final List<GameAction> redoStack;

  const GameState({
    required this.puzzle,
    this.selectedIndex,
    this.activeDigit,
    this.notesMode = false,
    this.mistakes = 0,
    this.moveCount = 0,
    this.hintsRemaining = 3,
    this.hintsUsed = 0,
    this.status = GameStatus.playing,
    this.invalidCells = const {},
    this.completedCells = const {},
    this.completionTick = 0,
    this.hint,
    this.result,
    this.undoStack = const [],
    this.redoStack = const [],
  });

  GameState copyWith({
    SudokuPuzzle? puzzle,
    int? selectedIndex,
    int? activeDigit,
    bool? notesMode,
    int? mistakes,
    int? moveCount,
    int? hintsRemaining,
    int? hintsUsed,
    GameStatus? status,
    Set<int>? invalidCells,
    Set<int>? completedCells,
    int? completionTick,
    SudokuHint? hint,
    WinResult? result,
    List<GameAction>? undoStack,
    List<GameAction>? redoStack,
    bool clearDigit = false,
    bool clearHint = false,
  }) {
    return GameState(
      puzzle: puzzle ?? this.puzzle,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      activeDigit: clearDigit ? null : (activeDigit ?? this.activeDigit),
      notesMode: notesMode ?? this.notesMode,
      mistakes: mistakes ?? this.mistakes,
      moveCount: moveCount ?? this.moveCount,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      status: status ?? this.status,
      invalidCells: invalidCells ?? this.invalidCells,
      completedCells: completedCells ?? this.completedCells,
      completionTick: completionTick ?? this.completionTick,
      hint: clearHint ? null : (hint ?? this.hint),
      result: result ?? this.result,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }

  bool get isPlaying => status == GameStatus.playing;
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
}
