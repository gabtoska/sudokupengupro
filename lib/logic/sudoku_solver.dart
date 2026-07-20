import 'dart:math' as math;

class SudokuSolver {
  const SudokuSolver._();

  static bool isValidPlacement(List<List<int>> grid, int row, int col, int num) {
    for (int i = 0; i < 9; i++) {
      if (grid[row][i] == num) return false;
      if (grid[i][col] == num) return false;
    }
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (grid[r][c] == num) return false;
      }
    }
    return true;
  }

  static bool solve(List<List<int>> grid) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          for (int num = 1; num <= 9; num++) {
            if (isValidPlacement(grid, row, col, num)) {
              grid[row][col] = num;
              if (solve(grid)) {
                return true;
              }
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  static int countSolutions(List<List<int>> grid, {int limit = 2}) {
    int count = 0;
    void backtrack() {
      if (count >= limit) return;
      for (int row = 0; row < 9; row++) {
        for (int col = 0; col < 9; col++) {
          if (grid[row][col] == 0) {
            for (int num = 1; num <= 9; num++) {
              if (isValidPlacement(grid, row, col, num)) {
                grid[row][col] = num;
                backtrack();
                grid[row][col] = 0;
                if (count >= limit) return;
              }
            }
            return;
          }
        }
      }
      count++;
    }

    backtrack();
    return count;
  }

  static bool hasUniqueSolution(List<List<int>> grid) {
    final copy = grid.map((row) => List<int>.from(row)).toList();
    return countSolutions(copy, limit: 2) == 1;
  }

  static List<List<int>> generateSolvedGrid({math.Random? random}) {
    final rng = random ?? math.Random();
    final grid = List.generate(9, (_) => List.filled(9, 0));

    _fillDiagonalBoxes(grid, rng);
    solve(grid);
    return grid;
  }

  static void _fillDiagonalBoxes(List<List<int>> grid, math.Random rng) {
    for (int box = 0; box < 9; box += 3) {
      _fillBox(grid, box, box, rng);
    }
  }

  static void _fillBox(List<List<int>> grid, int startRow, int startCol, math.Random rng) {
    final nums = [1, 2, 3, 4, 5, 6, 7, 8, 9]..shuffle(rng);
    int idx = 0;
    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        grid[r][c] = nums[idx++];
      }
    }
  }
}
