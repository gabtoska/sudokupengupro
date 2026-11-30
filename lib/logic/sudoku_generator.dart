import 'dart:math' as math;
import '../models/difficulty.dart';
import '../models/sudoku_cell.dart';
import '../models/sudoku_puzzle.dart';
import 'sudoku_solver.dart';

class SudokuGenerator {
  const SudokuGenerator._();

  static SudokuPuzzle generate(Difficulty difficulty, {math.Random? random}) {
    final rng = random ?? math.Random();
    final solvedGrid = SudokuSolver.generateSolvedGrid(random: rng);

    final puzzleGrid = solvedGrid.map((row) => List<int>.from(row)).toList();

    final positions = List.generate(81, (i) => i)..shuffle(rng);
    int removed = 0;
    int targetRemovals = difficulty.cellsToRemove;

    for (final pos in positions) {
      if (removed >= targetRemovals) break;

      final row = pos ~/ 9;
      final col = pos % 9;
      final backup = puzzleGrid[row][col];
      puzzleGrid[row][col] = 0;

      if (SudokuSolver.hasUniqueSolution(puzzleGrid)) {
        removed++;
      } else {
        puzzleGrid[row][col] = backup;
      }
    }

    final cells = <SudokuCell>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        cells.add(SudokuCell(
          row: r,
          col: c,
          givenValue: puzzleGrid[r][c] == 0 ? null : puzzleGrid[r][c],
        ));
      }
    }

    return SudokuPuzzle(
      difficulty: difficulty,
      cells: cells,
      solution: solvedGrid,
      createdAt: DateTime.now(),
    );
  }

  static Difficulty dailyDifficulty(DateTime date) =>
      Difficulty.values[(date.year * 10000 + date.month * 100 + date.day) % 4];

  static SudokuPuzzle generateDailyChallenge({DateTime? date}) {
    final dailyDate = date ?? DateTime.now();
    final seed = dailyDate.year * 10000 + dailyDate.month * 100 + dailyDate.day;
    final rng = math.Random(seed);

    final difficulty = dailyDifficulty(dailyDate);

    final puzzle = generate(difficulty, random: rng);
    return SudokuPuzzle(
      difficulty: difficulty,
      cells: puzzle.cells,
      solution: puzzle.solution,
      createdAt: DateTime.now(),
      isDailyChallenge: true,
      dailyDate: DateTime(dailyDate.year, dailyDate.month, dailyDate.day),
    );
  }
}
