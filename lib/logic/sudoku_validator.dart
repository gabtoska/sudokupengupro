import '../models/sudoku_puzzle.dart';

class SudokuValidator {
  const SudokuValidator._();

  static bool isCellValid(SudokuPuzzle puzzle, int row, int col) {
    final cell = puzzle.cellAt(row, col);
    if (cell.value == null) return true;

    final value = cell.value!;

    for (int c = 0; c < 9; c++) {
      if (c == col) continue;
      if (puzzle.cellAt(row, c).value == value) return false;
    }

    for (int r = 0; r < 9; r++) {
      if (r == row) continue;
      if (puzzle.cellAt(r, col).value == value) return false;
    }

    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (r == row && c == col) continue;
        if (puzzle.cellAt(r, c).value == value) return false;
      }
    }

    return true;
  }

  static List<int> getInvalidCellIndices(SudokuPuzzle puzzle) {
    final invalid = <int>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (!isCellValid(puzzle, r, c)) {
          invalid.add(r * 9 + c);
        }
      }
    }
    return invalid;
  }

  static bool isRowComplete(SudokuPuzzle puzzle, int row) {
    final values = <int>{};
    for (int c = 0; c < 9; c++) {
      final v = puzzle.cellAt(row, c).value;
      if (v == null || !values.add(v)) return false;
    }
    return true;
  }

  static bool isColComplete(SudokuPuzzle puzzle, int col) {
    final values = <int>{};
    for (int r = 0; r < 9; r++) {
      final v = puzzle.cellAt(r, col).value;
      if (v == null || !values.add(v)) return false;
    }
    return true;
  }

  static bool isBoxComplete(SudokuPuzzle puzzle, int box) {
    final values = <int>{};
    final boxRow = (box ~/ 3) * 3;
    final boxCol = (box % 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        final v = puzzle.cellAt(r, c).value;
        if (v == null || !values.add(v)) return false;
      }
    }
    return true;
  }

  static bool isPuzzleComplete(SudokuPuzzle puzzle) {
    for (int i = 0; i < 9; i++) {
      if (!isRowComplete(puzzle, i)) return false;
      if (!isColComplete(puzzle, i)) return false;
      if (!isBoxComplete(puzzle, i)) return false;
    }
    return true;
  }
}
