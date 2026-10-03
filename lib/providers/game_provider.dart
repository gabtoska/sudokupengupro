import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/sudoku_generator.dart';
import '../logic/sudoku_validator.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../models/sudoku_cell.dart';
import '../models/sudoku_puzzle.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';
import 'stats_provider.dart';

enum GameStatus { playing, won, lost }

class GameState {
  final SudokuPuzzle puzzle;
  final int? selectedIndex;
  final bool notesMode;
  final int mistakes;
  final int moveCount;
  final int hintsRemaining;
  final int hintsUsed;
  final Duration elapsedTime;
  final GameStatus status;
  final List<int> invalidCellIndices;
  final List<int> completedRowColsBoxes;
  final List<GameAction> undoStack;
  final List<GameAction> redoStack;

  const GameState({
    required this.puzzle,
    this.selectedIndex,
    this.notesMode = false,
    this.mistakes = 0,
    this.moveCount = 0,
    this.hintsRemaining = 3,
    this.hintsUsed = 0,
    this.elapsedTime = Duration.zero,
    this.status = GameStatus.playing,
    this.invalidCellIndices = const [],
    this.completedRowColsBoxes = const [],
    this.undoStack = const [],
    this.redoStack = const [],
  });

  GameState copyWith({
    SudokuPuzzle? puzzle,
    int? selectedIndex,
    bool? notesMode,
    int? mistakes,
    int? moveCount,
    int? hintsRemaining,
    int? hintsUsed,
    Duration? elapsedTime,
    GameStatus? status,
    List<int>? invalidCellIndices,
    List<int>? completedRowColsBoxes,
    List<GameAction>? undoStack,
    List<GameAction>? redoStack,
    bool clearSelection = false,
  }) {
    return GameState(
      puzzle: puzzle ?? this.puzzle,
      selectedIndex: clearSelection
          ? null
          : (selectedIndex ?? this.selectedIndex),
      notesMode: notesMode ?? this.notesMode,
      mistakes: mistakes ?? this.mistakes,
      moveCount: moveCount ?? this.moveCount,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      status: status ?? this.status,
      invalidCellIndices: invalidCellIndices ?? this.invalidCellIndices,
      completedRowColsBoxes:
          completedRowColsBoxes ?? this.completedRowColsBoxes,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }

  SudokuCell? get selectedCell =>
      selectedIndex != null ? puzzle.cells[selectedIndex!] : null;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
  bool get hasHints => hintsRemaining > 0;
}

class GameAction {
  final int cellIndex;
  final int? previousValue;
  final int? newValue;
  final Set<int> previousNotes;
  final Set<int> newNotes;
  final bool wasError;

  GameAction({
    required this.cellIndex,
    this.previousValue,
    this.newValue,
    required this.previousNotes,
    required this.newNotes,
    this.wasError = false,
  });
}

class GameNotifier extends Notifier<GameState> {
  late final StorageService _storage;
  late final AudioService _audio;
  late final HapticsService _haptics;

  @override
  GameState build() {
    _storage = ref.read(storageServiceProvider);
    _audio = ref.read(audioServiceProvider);
    _haptics = ref.read(hapticsServiceProvider);
    return GameState(puzzle: SudokuPuzzle.empty());
  }

  void newGame(Difficulty difficulty, {bool isDaily = false}) {
    final puzzle = isDaily
        ? SudokuGenerator.generateDailyChallenge()
        : SudokuGenerator.generate(difficulty);

    final hints = difficulty.maxHints;

    state = GameState(puzzle: puzzle, hintsRemaining: hints);

    _saveGame();
  }

  void resumeGame(SudokuPuzzle puzzle) {
    final difficulty = puzzle.difficulty;
    state = GameState(puzzle: puzzle, hintsRemaining: difficulty.maxHints);
  }

  void selectCell(int index) {
    if (state.status != GameStatus.playing) return;
    state = state.copyWith(selectedIndex: index);
    _haptics.selection();
  }

  void toggleNotesMode() {
    state = state.copyWith(notesMode: !state.notesMode);
    _haptics.light();
  }

  void enterNumber(int number) {
    if (state.status != GameStatus.playing) return;
    if (state.selectedIndex == null) return;

    final index = state.selectedIndex!;
    final cell = state.puzzle.cells[index];
    if (cell.isGiven) return;

    if (state.notesMode) {
      _toggleNote(index, number);
      return;
    }

    _placeNumber(index, number);
  }

  void _toggleNote(int index, int number) {
    final cell = state.puzzle.cells[index];
    final newNotes = Set<int>.from(cell.notes);
    if (newNotes.contains(number)) {
      newNotes.remove(number);
    } else {
      newNotes.add(number);
    }

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[index] = cell.copyWith(notes: newNotes);

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    state = state.copyWith(puzzle: puzzle, moveCount: state.moveCount + 1);
    _audio.playTap();
    _haptics.light();
    _saveGame();
  }

  void _placeNumber(int index, int number) {
    final cell = state.puzzle.cells[index];
    final previousValue = cell.userValue;
    final previousNotes = Set<int>.from(cell.notes);

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[index] = cell.copyWith(
      userValue: number,
      notes: {},
      isError: false,
    );

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    final settings = ref.read(settingsProvider);
    bool isError = false;

    if (settings.autoValidate) {
      final row = index ~/ 9;
      final col = index % 9;
      isError = !SudokuValidator.isCellValid(puzzle, row, col);

      if (isError) {
        newCells[index] = newCells[index].copyWith(isError: true);
      }
    }

    final invalidIndices = SudokuValidator.getInvalidCellIndices(puzzle);

    final action = GameAction(
      cellIndex: index,
      previousValue: previousValue,
      newValue: number,
      previousNotes: previousNotes,
      newNotes: {},
      wasError: isError,
    );

    final newMistakes = isError ? state.mistakes + 1 : state.mistakes;
    final mistakeLimit = settings.mistakeLimit;
    final newStatus = newMistakes >= mistakeLimit && mistakeLimit > 0
        ? GameStatus.lost
        : GameStatus.playing;

    final completed = _checkCompletions(puzzle, index);

    state = state.copyWith(
      puzzle: puzzle,
      mistakes: newMistakes,
      moveCount: state.moveCount + 1,
      invalidCellIndices: invalidIndices,
      completedRowColsBoxes: completed,
      undoStack: [...state.undoStack, action],
      redoStack: [],
      status: newStatus,
    );

    if (isError) {
      _audio.playError();
      _haptics.error();
    } else {
      _audio.playTap();
      _haptics.light();
    }

    if (completed.isNotEmpty) {
      _audio.playSuccess();
      _haptics.success();
    }

    if (SudokuValidator.isPuzzleComplete(puzzle)) {
      state = state.copyWith(status: GameStatus.won);
      _audio.playWin();
      _haptics.success();
      _recordWin();
      _storage.clearCurrentGame();
    } else {
      _saveGame();
    }
  }

  List<int> _checkCompletions(SudokuPuzzle puzzle, int cellIndex) {
    final completed = <int>[];
    final row = cellIndex ~/ 9;
    final col = cellIndex % 9;
    final box = (row ~/ 3) * 3 + (col ~/ 3);

    if (SudokuValidator.isRowComplete(puzzle, row)) {
      completed.add(100 + row);
    }
    if (SudokuValidator.isColComplete(puzzle, col)) {
      completed.add(200 + col);
    }
    if (SudokuValidator.isBoxComplete(puzzle, box)) {
      completed.add(300 + box);
    }

    return completed;
  }

  void eraseCell() {
    if (state.status != GameStatus.playing) return;
    if (state.selectedIndex == null) return;

    final index = state.selectedIndex!;
    final cell = state.puzzle.cells[index];
    if (cell.isGiven) return;
    if (cell.userValue == null && cell.notes.isEmpty) return;

    final previousValue = cell.userValue;
    final previousNotes = Set<int>.from(cell.notes);

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[index] = cell.copyWith(
      clearUserValue: true,
      notes: {},
      isError: false,
    );

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    final invalidIndices = SudokuValidator.getInvalidCellIndices(puzzle);

    final action = GameAction(
      cellIndex: index,
      previousValue: previousValue,
      newValue: null,
      previousNotes: previousNotes,
      newNotes: {},
    );

    state = state.copyWith(
      puzzle: puzzle,
      moveCount: state.moveCount + 1,
      invalidCellIndices: invalidIndices,
      undoStack: [...state.undoStack, action],
      redoStack: [],
    );

    _audio.playTap();
    _haptics.light();
    _saveGame();
  }

  void undo() {
    if (state.undoStack.isEmpty) return;

    final action = state.undoStack.last;
    final cell = state.puzzle.cells[action.cellIndex];

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[action.cellIndex] = cell.copyWith(
      userValue: action.previousValue,
      notes: action.previousNotes,
      isError: false,
      clearUserValue: action.previousValue == null,
    );

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    final invalidIndices = SudokuValidator.getInvalidCellIndices(puzzle);

    state = state.copyWith(
      puzzle: puzzle,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, action],
      invalidCellIndices: invalidIndices,
      selectedIndex: action.cellIndex,
    );

    _haptics.light();
    _saveGame();
  }

  void redo() {
    if (state.redoStack.isEmpty) return;

    final action = state.redoStack.last;
    final cell = state.puzzle.cells[action.cellIndex];

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[action.cellIndex] = cell.copyWith(
      userValue: action.newValue,
      notes: action.newNotes,
      isError: action.wasError,
      clearUserValue: action.newValue == null,
    );

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    final invalidIndices = SudokuValidator.getInvalidCellIndices(puzzle);

    state = state.copyWith(
      puzzle: puzzle,
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
      undoStack: [...state.undoStack, action],
      invalidCellIndices: invalidIndices,
      selectedIndex: action.cellIndex,
    );

    _haptics.light();
    _saveGame();
  }

  void useHint() {
    if (state.status != GameStatus.playing) return;
    if (state.hintsRemaining <= 0) return;
    if (state.selectedIndex == null) return;

    final index = state.selectedIndex!;
    final cell = state.puzzle.cells[index];
    if (cell.isGiven) return;

    final row = index ~/ 9;
    final col = index % 9;
    final correctValue = state.puzzle.solution[row][col];
    if (cell.value == correctValue) return;

    final previousValue = cell.userValue;
    final previousNotes = Set<int>.from(cell.notes);

    final newCells = List<SudokuCell>.from(state.puzzle.cells);
    newCells[index] = cell.copyWith(
      userValue: correctValue,
      notes: {},
      isError: false,
    );

    final puzzle = SudokuPuzzle(
      difficulty: state.puzzle.difficulty,
      cells: newCells,
      solution: state.puzzle.solution,
      createdAt: state.puzzle.createdAt,
      isDailyChallenge: state.puzzle.isDailyChallenge,
      dailyDate: state.puzzle.dailyDate,
    );

    final invalidIndices = SudokuValidator.getInvalidCellIndices(puzzle);
    final completed = _checkCompletions(puzzle, index);

    final action = GameAction(
      cellIndex: index,
      previousValue: previousValue,
      newValue: correctValue,
      previousNotes: previousNotes,
      newNotes: {},
    );

    state = state.copyWith(
      puzzle: puzzle,
      hintsRemaining: state.hintsRemaining - 1,
      hintsUsed: state.hintsUsed + 1,
      moveCount: state.moveCount + 1,
      invalidCellIndices: invalidIndices,
      completedRowColsBoxes: completed,
      undoStack: [...state.undoStack, action],
      redoStack: [],
    );

    _audio.playSuccess();
    _haptics.success();

    if (SudokuValidator.isPuzzleComplete(puzzle)) {
      state = state.copyWith(status: GameStatus.won);
      _audio.playWin();
      _recordWin();
      _storage.clearCurrentGame();
    } else {
      _saveGame();
    }
  }

  void updateTimer(Duration elapsed) {
    state = state.copyWith(elapsedTime: elapsed);
  }

  void _saveGame() {
    if (state.status == GameStatus.playing) {
      _storage.saveCurrentGame(state.puzzle);
    }
  }

  void _recordWin() {
    final stats = GameStats(
      difficulty: state.puzzle.difficulty,
      timeElapsed: state.elapsedTime,
      mistakes: state.mistakes,
      hintsUsed: state.hintsUsed,
      completedAt: DateTime.now(),
      isDailyChallenge: state.puzzle.isDailyChallenge,
    );

    ref.read(statsProvider.notifier).addGameStats(stats);

    if (state.puzzle.isDailyChallenge && state.puzzle.dailyDate != null) {
      final dateKey = state.puzzle.dailyDate!.toIso8601String().substring(
        0,
        10,
      );
      _storage.setDailyCompleted(dateKey, true);
      _storage.setLastDailyDate(dateKey);
    }
  }

  bool hasSavedGame() {
    return _storage.loadCurrentGame() != null;
  }

  void loadSavedGame() {
    final puzzle = _storage.loadCurrentGame();
    if (puzzle != null) {
      resumeGame(puzzle);
    }
  }

  void clearSelection() {
    state = state.copyWith(clearSelection: true);
  }
}

final gameProvider = NotifierProvider<GameNotifier, GameState>(
  GameNotifier.new,
);
