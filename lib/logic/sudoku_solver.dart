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

  /// Counts solutions up to [limit]. Always branches on the cell with the
  /// fewest candidates, which keeps sparse expert grids fast.
  static int countSolutions(List<List<int>> grid, {int limit = 2}) {
    final rows = List.filled(9, 0);
    final cols = List.filled(9, 0);
    final boxes = List.filled(9, 0);
    final empty = <int>[];
    for (var i = 0; i < 81; i++) {
      final r = i ~/ 9, c = i % 9;
      final v = grid[r][c];
      if (v == 0) {
        empty.add(i);
        continue;
      }
      final bit = 1 << v;
      final b = (r ~/ 3) * 3 + c ~/ 3;
      if ((rows[r] | cols[c] | boxes[b]) & bit != 0) return 0;
      rows[r] |= bit;
      cols[c] |= bit;
      boxes[b] |= bit;
    }

    var count = 0;
    void search(int depth) {
      if (depth == empty.length) {
        count++;
        return;
      }
      var best = depth, bestMask = 0, bestCount = 10;
      for (var k = depth; k < empty.length; k++) {
        final i = empty[k];
        final r = i ~/ 9, c = i % 9;
        final used = rows[r] | cols[c] | boxes[(r ~/ 3) * 3 + c ~/ 3];
        final mask = 0x3FE ^ used;
        var n = 0;
        for (var m = mask; m != 0; m &= m - 1) {
          n++;
        }
        if (n < bestCount) {
          best = k;
          bestMask = mask;
          bestCount = n;
          if (n <= 1) break;
        }
      }
      if (bestCount == 0) return;
      final cell = empty[best];
      empty[best] = empty[depth];
      empty[depth] = cell;
      final r = cell ~/ 9, c = cell % 9, b = (r ~/ 3) * 3 + c ~/ 3;
      for (var m = bestMask; m != 0 && count < limit; m &= m - 1) {
        final bit = m ^ (m & (m - 1));
        rows[r] |= bit;
        cols[c] |= bit;
        boxes[b] |= bit;
        search(depth + 1);
        rows[r] ^= bit;
        cols[c] ^= bit;
        boxes[b] ^= bit;
      }
      empty[depth] = empty[best];
      empty[best] = cell;
    }

    search(0);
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
