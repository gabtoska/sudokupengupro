import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sudokupengupro/logic/hint_engine.dart';
import 'package:sudokupengupro/logic/streaks.dart';
import 'package:sudokupengupro/logic/sudoku_generator.dart';
import 'package:sudokupengupro/logic/sudoku_solver.dart';
import 'package:sudokupengupro/models/app_settings.dart';
import 'package:sudokupengupro/models/difficulty.dart';
import 'package:sudokupengupro/models/game_stats.dart';
import 'package:sudokupengupro/models/saved_game.dart';
import 'package:sudokupengupro/providers/game_provider.dart';
import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/providers/stats_provider.dart';
import 'package:sudokupengupro/services/storage_service.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late StorageService storage;
  GameNotifier game() => container.read(gameProvider.notifier);
  GameState state() => container.read(gameProvider);

  int emptyCell([int skip = 0]) =>
      state().puzzle.cells.where((c) => c.isEmpty).elementAt(skip).index;
  int right(int i) => state().puzzle.solutionAt(i);
  int wrong(int i) => right(i) % 9 + 1;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
    container = ProviderContainer(overrides: testOverrides(storage));
    game().startPuzzle(samplePuzzle());
  });

  group('entries', () {
    test('a wrong number that breaks no rule is still a mistake', () {
      final cands = HintEngine.candidates(state().puzzle);
      final i = cands.keys.firstWhere((k) => cands[k]!.length > 1);
      game().selectCell(i);
      game().enterNumber(cands[i]!.firstWhere((v) => v != right(i)));
      expect(state().puzzle.cells[i].isError, isTrue);
      expect(state().mistakes, 1);
    });

    test('with checking off, nothing counts as a mistake', () async {
      await container
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(autoValidate: false));
      final i = emptyCell();
      game().selectCell(i);
      game().enterNumber(wrong(i));
      expect(state().mistakes, 0);
      expect(state().puzzle.cells[i].isError, isFalse);
    });

    test('the same digit twice takes it back', () {
      final i = emptyCell();
      game().selectCell(i);
      game().enterNumber(right(i));
      game().enterNumber(right(i));
      expect(state().puzzle.cells[i].isEmpty, isTrue);
    });

    test('placing clears peer notes, and undo restores them', () {
      game().fillNotes();
      bool noted(int p, int v) => state().puzzle.cells[p].notes.contains(v);
      final i = state()
          .puzzle
          .cells
          .where((c) => c.isEmpty)
          .map((c) => c.index)
          .firstWhere(
              (i) => HintEngine.peersOf(i).any((p) => noted(p, right(i))));
      final v = right(i);
      final peers = HintEngine.peersOf(i).where((p) => noted(p, v)).toList();
      game().selectCell(i);
      game().enterNumber(v);
      expect(peers.any((p) => noted(p, v)), isFalse);
      game().undo();
      expect(peers.every((p) => noted(p, v)), isTrue);
    });

    test('notes are undoable', () {
      final i = emptyCell();
      game().selectCell(i);
      game().toggleNotesMode();
      game().enterNumber(4);
      expect(state().puzzle.cells[i].notes, {4});
      game().undo();
      expect(state().puzzle.cells[i].notes, isEmpty);
    });

    test('digit-first mode places the chosen digit on tap', () async {
      await container
          .read(settingsProvider.notifier)
          .update((s) => s.copyWith(digitFirst: true));
      final i = emptyCell();
      game().tapDigit(right(i));
      game().tapCell(i);
      expect(state().puzzle.cells[i].value, right(i));
    });

    test('reaching the limit loses, records it and drops the save', () {
      for (var k = 0; k < 3; k++) {
        final i = emptyCell();
        game().selectCell(i);
        game().enterNumber(wrong(i));
      }
      expect(state().status, GameStatus.lost);
      expect(storage.losses, 1);
      expect(storage.loadCurrentGame(), isNull);
      game().restart();
      expect(state().puzzle.progress, 0);
      expect(state().isPlaying, isTrue);
    });

    test('finishing a unit reports real cell indices', () {
      final row = HintEngine.units.firstWhere((u) => u.name == 'row 1').cells;
      for (final i in row.where((i) => state().puzzle.cells[i].isEmpty)) {
        game().selectCell(i);
        game().enterNumber(right(i));
      }
      expect(state().completedCells, containsAll(row));
      expect(state().completionTick, greaterThan(0));
    });
  });

  group('hints', () {
    test('undoing a hint leaves the cell editable (was unsolvable)', () {
      final i = emptyCell();
      game().selectCell(i);
      game().enterNumber(wrong(i));
      game().requestHint();
      expect(state().hint!.cell, i);
      game().applyHint();
      expect(state().puzzle.cells[i].value, right(i));
      expect(state().puzzle.cells[i].isLocked, isTrue);

      game().undo();
      expect(state().puzzle.cells[i].value, wrong(i));
      expect(state().puzzle.cells[i].isLocked, isFalse);
      game().eraseCell();
      expect(state().puzzle.cells[i].isEmpty, isTrue);
    });

    test('reopening the same hint is free', () {
      game().requestHint();
      final left = state().hintsRemaining;
      expect(left, state().puzzle.difficulty.maxHints - 1);
      game().dismissHint();
      game().requestHint();
      expect(state().hint, isNotNull);
      expect(state().hintsRemaining, left);
    });

    test('every hint is right, at every difficulty, to the end', () {
      for (final d in Difficulty.values) {
        var puzzle = SudokuGenerator.generate(d);
        for (var hint = HintEngine.find(puzzle);
            hint != null;
            hint = HintEngine.find(puzzle)) {
          expect(hint.value, puzzle.solutionAt(hint.cell),
              reason: '${d.name}: ${hint.technique}');
          puzzle = puzzle.withCells({
            hint.cell: puzzle.cells[hint.cell].copyWith(userValue: hint.value),
          });
        }
        expect(puzzle.isSolvedCorrectly, isTrue);
      }
    });
  });

  group('saving', () {
    test('resuming keeps time, mistakes, moves and hints', () {
      final i = emptyCell();
      game().selectCell(i);
      game().enterNumber(wrong(i));
      game().requestHint();
      container.read(elapsedProvider.notifier).set(const Duration(seconds: 95));
      game().save();
      final hints = state().hintsRemaining;

      container = ProviderContainer(overrides: testOverrides(storage));
      expect(game().loadSavedGame(), isTrue);
      expect(container.read(elapsedProvider), const Duration(seconds: 95));
      expect(state().mistakes, 1);
      expect(state().moveCount, 1);
      expect(state().hintsRemaining, hints);
      expect(state().puzzle.cells[i].isError, isTrue);
    });

    test('old saves load, and a corrupted hint cell is healed', () {
      final json = samplePuzzle().toJson();
      final given = samplePuzzle().cells.firstWhere((c) => c.isGiven);
      ((json['cells'] as List)[given.index] as Map)['userValue'] =
          given.givenValue! % 9 + 1;
      final saved = SavedGame.fromJson(json);
      expect(saved.puzzle.cells[given.index].value, given.givenValue);
      expect(saved.elapsed, Duration.zero);
    });

    test('the clock stops while paused', () {
      game().tick();
      game().pause();
      game().tick();
      expect(container.read(elapsedProvider), const Duration(seconds: 1));
      game().resume();
      game().tick();
      expect(container.read(elapsedProvider), const Duration(seconds: 2));
    });
  });

  test('solving records the win, best time and achievements', () {
    for (final c in state().puzzle.cells.where((c) => c.isEmpty).toList()) {
      game().selectCell(c.index);
      game().enterNumber(right(c.index));
    }
    expect(state().status, GameStatus.won);
    expect(state().result!.isNewBest, isTrue);
    expect(state().result!.unlocked.map((a) => a.id),
        containsAll(['first', 'perfect']));
    expect(container.read(statsProvider), hasLength(1));
    expect(storage.loadCurrentGame(), isNull);
  });

  test('daily puzzles are stable per date and uniquely solvable', () {
    final date = DateTime(2026, 11, 30);
    final a = SudokuGenerator.generateDailyChallenge(date: date);
    final b = SudokuGenerator.generateDailyChallenge(date: date);
    expect(a.cells.map((c) => c.value), b.cells.map((c) => c.value));
    final grid = [
      for (var r = 0; r < 9; r++)
        [for (var c = 0; c < 9; c++) a.cellAt(r, c).value ?? 0],
    ];
    expect(SudokuSolver.countSolutions(grid), 1);
    // Dropping a lone digit pair must be able to expose a second solution.
    expect(
      SudokuSolver.countSolutions(List.generate(9, (_) => List.filled(9, 0))),
      2,
    );
  });

  group('streaks', () {
    final today = DateTime(2026, 3, 30);
    DateTime ago(int n) => DateTime(2026, 3, 30 - n);

    test('counts through today, across daylight saving', () {
      expect(computeStreaks([ago(0), ago(1), ago(2)], today: today),
          (current: 3, best: 3));
    });
    test('today still open keeps the streak', () {
      expect(computeStreaks([ago(1), ago(2)], today: today).current, 2);
    });
    test('a gap ends it but the best survives', () {
      expect(computeStreaks([ago(5), ago(6), ago(7), ago(0)], today: today),
          (current: 1, best: 3));
    });
    test('catching up on an old daily does not count', () {
      final late = GameStats(
        difficulty: Difficulty.easy,
        timeElapsed: const Duration(minutes: 1),
        mistakes: 0,
        hintsUsed: 0,
        completedAt: today,
        isDailyChallenge: true,
        dailyDate: ago(4),
      );
      expect(summarize([late], today: today).currentStreak, 0);
    });
  });

  test('the old dark mode choice is kept', () {
    expect(AppSettings.fromJson({'isDarkMode': true}).themeMode, ThemeMode.dark);
    expect(AppSettings.fromJson({}).themeMode, ThemeMode.system);
  });
}
