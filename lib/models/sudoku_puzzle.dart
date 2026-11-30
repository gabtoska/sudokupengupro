import 'dart:convert';
import 'difficulty.dart';
import 'sudoku_cell.dart';

class SudokuPuzzle {
  final Difficulty difficulty;
  final List<SudokuCell> cells;
  final List<List<int>> solution;
  final DateTime createdAt;
  final bool isDailyChallenge;
  final DateTime? dailyDate;

  SudokuPuzzle({
    required this.difficulty,
    required this.cells,
    required this.solution,
    required this.createdAt,
    this.isDailyChallenge = false,
    this.dailyDate,
  });

  factory SudokuPuzzle.empty() => SudokuPuzzle(
        difficulty: Difficulty.easy,
        cells: List.generate(81, (i) => SudokuCell(row: i ~/ 9, col: i % 9)),
        solution: List.generate(9, (_) => List.filled(9, 0)),
        createdAt: DateTime.now(),
      );

  /// Copy with the given cells swapped in, keyed by board index.
  SudokuPuzzle withCells(Map<int, SudokuCell> changes) => SudokuPuzzle(
        difficulty: difficulty,
        cells: [
          for (var i = 0; i < cells.length; i++) changes[i] ?? cells[i],
        ],
        solution: solution,
        createdAt: createdAt,
        isDailyChallenge: isDailyChallenge,
        dailyDate: dailyDate,
      );

  /// The same puzzle with every player entry removed.
  SudokuPuzzle cleared() => withCells({
        for (final c in cells)
          c.index: SudokuCell(
            row: c.row,
            col: c.col,
            givenValue: c.givenValue,
          ),
      });

  int solutionAt(int index) => solution[index ~/ 9][index % 9];

  /// Share of the originally empty cells that are now filled, 0–1.
  double get progress {
    final open = cells.where((c) => !c.isGiven).length;
    if (open == 0) return 0;
    return cells.where((c) => !c.isGiven && c.value != null).length / open;
  }

  SudokuCell cellAt(int row, int col) => cells[row * 9 + col];

  List<SudokuCell> cellsInRow(int row) =>
      cells.where((c) => c.row == row).toList();

  List<SudokuCell> cellsInCol(int col) =>
      cells.where((c) => c.col == col).toList();

  List<SudokuCell> cellsInBox(int box) =>
      cells.where((c) => c.box == box).toList();

  bool get isComplete =>
      cells.every((c) => c.value != null && !c.isError);

  bool get isSolvedCorrectly {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (cellAt(r, c).value != solution[r][c]) return false;
      }
    }
    return true;
  }

  int get filledCount => cells.where((c) => c.value != null).length;

  int get emptyCount => cells.where((c) => c.value == null).length;

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty.name,
        'cells': cells.map((c) => c.toJson()).toList(),
        'solution': solution,
        'createdAt': createdAt.toIso8601String(),
        'isDailyChallenge': isDailyChallenge,
        'dailyDate': dailyDate?.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory SudokuPuzzle.fromJson(Map<String, dynamic> json) => SudokuPuzzle(
        difficulty: Difficulty.fromString(json['difficulty'] as String),
        cells: (json['cells'] as List)
            .map((c) => SudokuCell.fromJson(c as Map<String, dynamic>))
            .toList(),
        solution: (json['solution'] as List)
            .map((row) => (row as List).map((e) => e as int).toList())
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        isDailyChallenge: json['isDailyChallenge'] as bool? ?? false,
        dailyDate: json['dailyDate'] != null
            ? DateTime.parse(json['dailyDate'] as String)
            : null,
      );

  factory SudokuPuzzle.fromJsonString(String jsonString) =>
      SudokuPuzzle.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
}
