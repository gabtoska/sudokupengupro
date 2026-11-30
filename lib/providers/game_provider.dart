import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/achievements.dart';
import '../logic/hint_engine.dart';
import '../logic/streaks.dart';
import '../logic/sudoku_generator.dart';
import '../logic/sudoku_validator.dart';
import '../models/difficulty.dart';
import '../models/game_state.dart';
import '../models/game_stats.dart';
import '../models/saved_game.dart';
import '../models/sudoku_cell.dart';
import '../models/sudoku_puzzle.dart';
import '../services/audio_service.dart';
import '../services/haptics_service.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';
import 'stats_provider.dart';

export '../models/game_state.dart';

/// Elapsed time lives apart from [GameState] so the clock can tick every
/// second without rebuilding the board.
class ElapsedNotifier extends Notifier<Duration> {
  @override
  Duration build() => Duration.zero;

  void set(Duration value) => state = value;
}

final elapsedProvider =
    NotifierProvider<ElapsedNotifier, Duration>(ElapsedNotifier.new);

/// The resumable game, if any. Invalidated whenever the save slot changes.
final savedGameProvider = Provider<SavedGame?>(
  (ref) => ref.watch(storageServiceProvider).loadCurrentGame(),
);

class GameNotifier extends Notifier<GameState> {
  late StorageService _storage;
  late AudioService _audio;
  late HapticsService _haptics;

  /// Board the current hint was paid for; reopening it there is free.
  SudokuPuzzle? _paidHintBoard;

  @override
  GameState build() {
    _storage = ref.read(storageServiceProvider);
    _audio = ref.read(audioServiceProvider);
    _haptics = ref.read(hapticsServiceProvider);
    return GameState(puzzle: SudokuPuzzle.empty());
  }

  Duration get _elapsed => ref.read(elapsedProvider);

  void _setElapsed(Duration d) => ref.read(elapsedProvider.notifier).set(d);

  // ── Lifecycle ─────────────────────────────────────────────

  void newGame(Difficulty difficulty) =>
      startPuzzle(SudokuGenerator.generate(difficulty));

  void newDaily(DateTime date) =>
      startPuzzle(SudokuGenerator.generateDailyChallenge(date: date));

  void startPuzzle(SudokuPuzzle puzzle) {
    _paidHintBoard = null;
    _setElapsed(Duration.zero);
    state = GameState(
      puzzle: puzzle,
      hintsRemaining: puzzle.difficulty.maxHints,
    );
    save();
  }

  /// Restarts the current puzzle from its givens.
  void restart() => startPuzzle(state.puzzle.cleared());

  bool loadSavedGame() {
    final saved = _storage.loadCurrentGame();
    if (saved == null) return false;
    _paidHintBoard = null;
    _setElapsed(saved.elapsed);
    state = GameState(
      puzzle: saved.puzzle,
      mistakes: saved.mistakes,
      moveCount: saved.moveCount,
      hintsRemaining: saved.hintsRemaining,
      hintsUsed: saved.hintsUsed,
      invalidCells: _conflicts(saved.puzzle),
    );
    return true;
  }

  void pause() {
    if (!state.isPlaying) return;
    state = state.copyWith(status: GameStatus.paused, clearHint: true);
    save();
  }

  void resume() {
    if (state.status != GameStatus.paused) return;
    state = state.copyWith(status: GameStatus.playing);
  }

  void tick() {
    if (!state.isPlaying) return;
    final next = _elapsed + const Duration(seconds: 1);
    _setElapsed(next);
    if (next.inSeconds % 10 == 0) save();
  }

  void save() {
    if (state.status != GameStatus.playing &&
        state.status != GameStatus.paused) {
      return;
    }
    _storage.saveCurrentGame(SavedGame(
      puzzle: state.puzzle,
      elapsed: _elapsed,
      mistakes: state.mistakes,
      moveCount: state.moveCount,
      hintsRemaining: state.hintsRemaining,
      hintsUsed: state.hintsUsed,
    ));
    ref.invalidate(savedGameProvider);
  }

  void _clearSave() {
    _storage.clearCurrentGame();
    ref.invalidate(savedGameProvider);
  }

  // ── Input ─────────────────────────────────────────────────

  void selectCell(int index) {
    if (!state.isPlaying) return;
    state = state.copyWith(selectedIndex: index);
    _haptics.selection();
  }

  /// A tap on the board: selects, or places the active digit in digit-first
  /// mode.
  void tapCell(int index) {
    selectCell(index);
    final digit = state.activeDigit;
    if (digit != null && ref.read(settingsProvider).digitFirst) {
      enterNumber(digit);
    }
  }

  /// A tap on the number pad.
  void tapDigit(int number) {
    if (!state.isPlaying) return;
    if (!ref.read(settingsProvider).digitFirst) {
      enterNumber(number);
      return;
    }
    _haptics.selection();
    state = state.activeDigit == number
        ? state.copyWith(clearDigit: true)
        : state.copyWith(activeDigit: number);
  }

  void moveSelection(int dRow, int dCol) {
    if (!state.isPlaying) return;
    final i = state.selectedIndex;
    if (i == null) {
      state = state.copyWith(selectedIndex: 40);
      return;
    }
    final row = (i ~/ 9 + dRow + 9) % 9;
    final col = (i % 9 + dCol + 9) % 9;
    state = state.copyWith(selectedIndex: row * 9 + col);
  }

  void toggleNotesMode() {
    if (!state.isPlaying) return;
    state = state.copyWith(notesMode: !state.notesMode);
    _haptics.light();
  }

  void enterNumber(int number) {
    final index = state.selectedIndex;
    if (!state.isPlaying || index == null) return;
    final cell = state.puzzle.cells[index];
    if (cell.isLocked) return;

    if (state.notesMode) {
      if (cell.value != null) return;
      final notes = cell.notes.toSet();
      if (!notes.remove(number)) notes.add(number);
      _apply({index: cell.copyWith(notes: notes)});
      _feedback();
    } else if (cell.userValue == number) {
      // Entering the same digit again takes it back.
      eraseCell();
    } else {
      _place(index, number);
    }
  }

  void eraseCell() {
    final index = state.selectedIndex;
    if (!state.isPlaying || index == null) return;
    final cell = state.puzzle.cells[index];
    if (cell.isLocked || (cell.userValue == null && cell.notes.isEmpty)) return;
    _apply({
      index: cell.copyWith(clearUserValue: true, notes: {}, isError: false),
    });
    _feedback();
  }

  /// Pencils in every candidate allowed by the current board.
  void fillNotes() {
    if (!state.isPlaying) return;
    final changes = <int, SudokuCell>{};
    HintEngine.candidates(state.puzzle, trustEntries: true)
        .forEach((i, notes) {
      final cell = state.puzzle.cells[i];
      if (cell.notes.length != notes.length || !cell.notes.containsAll(notes)) {
        changes[i] = cell.copyWith(notes: notes);
      }
    });
    if (changes.isEmpty) return;
    _apply(changes);
    _feedback();
  }

  void _place(int index, int number, {bool isHint = false}) {
    final settings = ref.read(settingsProvider);
    final cells = state.puzzle.cells;
    final wrong = settings.autoValidate &&
        !isHint &&
        number != state.puzzle.solutionAt(index);

    final changes = {
      index: cells[index].copyWith(
        userValue: number,
        notes: {},
        isError: wrong,
        isHint: isHint,
      ),
    };
    if (settings.autoRemoveNotes && !wrong) {
      for (final p in HintEngine.peersOf(index)) {
        if (!cells[p].notes.contains(number)) continue;
        changes[p] =
            cells[p].copyWith(notes: cells[p].notes.toSet()..remove(number));
      }
    }
    final next = _applied(changes);
    final completed = _completedUnits(next.puzzle, index);
    final mistakes = state.mistakes + (wrong ? 1 : 0);
    final lost =
        wrong && settings.mistakeLimit > 0 && mistakes >= settings.mistakeLimit;
    // One update per move, so listeners see the move and its outcome together.
    state = next.copyWith(
      mistakes: mistakes,
      completedCells: completed,
      completionTick: state.completionTick + (completed.isEmpty ? 0 : 1),
      status: lost ? GameStatus.lost : null,
    );

    if (!lost && SudokuValidator.isPuzzleComplete(state.puzzle)) {
      _win();
      return;
    }
    if (lost) {
      ref.read(statsProvider.notifier).recordLoss();
      _clearSave();
    } else {
      save();
    }

    if (wrong) {
      _audio.playError();
      _haptics.error();
    } else if (completed.isNotEmpty) {
      _audio.playSuccess();
      _haptics.success();
    } else {
      _audio.playTap();
      _haptics.light();
    }
  }

  /// Applies cell changes as one undoable step.
  void _apply(Map<int, SudokuCell> changes) => state = _applied(changes);

  GameState _applied(Map<int, SudokuCell> changes) {
    final action = GameAction(
      {for (final i in changes.keys) i: state.puzzle.cells[i]},
      changes,
    );
    final puzzle = state.puzzle.withCells(changes);
    return state.copyWith(
      puzzle: puzzle,
      moveCount: state.moveCount + 1,
      invalidCells: _conflicts(puzzle),
      completedCells: const {},
      undoStack: [...state.undoStack, action],
      redoStack: const [],
      clearHint: true,
    );
  }

  void _feedback() {
    _audio.playTap();
    _haptics.light();
    save();
  }

  void undo() {
    if (!state.isPlaying || !state.canUndo) return;
    final action = state.undoStack.last;
    _restore(
      action.before,
      action.focusIndex,
      undo: state.undoStack.sublist(0, state.undoStack.length - 1),
      redo: [...state.redoStack, action],
    );
  }

  void redo() {
    if (!state.isPlaying || !state.canRedo) return;
    final action = state.redoStack.last;
    _restore(
      action.after,
      action.focusIndex,
      undo: [...state.undoStack, action],
      redo: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
  }

  void _restore(
    Map<int, SudokuCell> cells,
    int focus, {
    required List<GameAction> undo,
    required List<GameAction> redo,
  }) {
    final puzzle = state.puzzle.withCells(cells);
    state = state.copyWith(
      puzzle: puzzle,
      invalidCells: _conflicts(puzzle),
      completedCells: const {},
      selectedIndex: focus,
      undoStack: undo,
      redoStack: redo,
      clearHint: true,
    );
    _haptics.light();
    save();
  }

  // ── Hints ─────────────────────────────────────────────────

  /// Opens an explained hint. Costs one hint unless this exact board's hint
  /// was already paid for.
  void requestHint() {
    if (!state.isPlaying || state.hint != null) return;
    final paid = identical(_paidHintBoard, state.puzzle);
    if (!paid && state.hintsRemaining <= 0) return;
    final hint = HintEngine.find(state.puzzle);
    if (hint == null) return;

    _paidHintBoard = state.puzzle;
    state = state.copyWith(
      hint: hint,
      selectedIndex: hint.cell,
      hintsRemaining: paid ? null : state.hintsRemaining - 1,
      hintsUsed: paid ? null : state.hintsUsed + 1,
    );
    _haptics.medium();
    save();
  }

  void dismissHint() => state = state.copyWith(clearHint: true);

  void applyHint() {
    final hint = state.hint;
    if (hint == null || !state.isPlaying) return;
    _place(hint.cell, hint.value, isHint: true);
  }

  // ── Results ───────────────────────────────────────────────

  static Set<int> _conflicts(SudokuPuzzle puzzle) =>
      SudokuValidator.getInvalidCellIndices(puzzle).toSet();

  static Set<int> _completedUnits(SudokuPuzzle puzzle, int index) {
    final done = <int>{};
    for (final unit in HintEngine.units) {
      if (!unit.cells.contains(index)) continue;
      final values = unit.cells.map((i) => puzzle.cells[i].value).toSet();
      if (values.length == 9 && !values.contains(null)) done.addAll(unit.cells);
    }
    return done;
  }

  void _win() {
    final puzzle = state.puzzle;
    final statsNotifier = ref.read(statsProvider.notifier);
    final before = statsNotifier.getSummary();
    final unlockedBefore = achievementsFor(ref.read(statsProvider), before)
        .where((a) => a.unlocked)
        .map((a) => a.id)
        .toSet();

    final stats = GameStats(
      difficulty: puzzle.difficulty,
      timeElapsed: _elapsed,
      mistakes: state.mistakes,
      hintsUsed: state.hintsUsed,
      completedAt: DateTime.now(),
      isDailyChallenge: puzzle.isDailyChallenge,
      dailyDate: puzzle.dailyDate,
    );
    if (puzzle.isDailyChallenge && puzzle.dailyDate != null) {
      _storage.setDailyCompleted(dateKey(puzzle.dailyDate!), true);
    }
    statsNotifier.addGameStats(stats);
    _clearSave();

    final best = before.bestTimes[puzzle.difficulty];
    final unlocked =
        achievementsFor(ref.read(statsProvider), statsNotifier.getSummary())
            .where((a) => a.unlocked && !unlockedBefore.contains(a.id))
            .toList();
    state = state.copyWith(
      status: GameStatus.won,
      result: WinResult(
        stats: stats,
        isNewBest: best == null || stats.timeElapsed < best,
        unlocked: unlocked,
      ),
    );
    _audio.playWin();
    _haptics.success();
  }
}

final gameProvider =
    NotifierProvider<GameNotifier, GameState>(GameNotifier.new);
