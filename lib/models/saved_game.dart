import 'sudoku_puzzle.dart';

/// Everything needed to resume a game exactly where it was left.
class SavedGame {
  final SudokuPuzzle puzzle;
  final Duration elapsed;
  final int mistakes;
  final int moveCount;
  final int hintsRemaining;
  final int hintsUsed;

  const SavedGame({
    required this.puzzle,
    required this.elapsed,
    required this.mistakes,
    required this.moveCount,
    required this.hintsRemaining,
    required this.hintsUsed,
  });

  Map<String, dynamic> toJson() => {
        'puzzle': puzzle.toJson(),
        'elapsedSeconds': elapsed.inSeconds,
        'mistakes': mistakes,
        'moveCount': moveCount,
        'hintsRemaining': hintsRemaining,
        'hintsUsed': hintsUsed,
      };

  factory SavedGame.fromJson(Map<String, dynamic> json) {
    // Version 1 stored only the puzzle, at the top level.
    if (!json.containsKey('puzzle')) {
      final puzzle = SudokuPuzzle.fromJson(json);
      return SavedGame(
        puzzle: puzzle,
        elapsed: Duration.zero,
        mistakes: 0,
        moveCount: 0,
        hintsRemaining: puzzle.difficulty.maxHints,
        hintsUsed: 0,
      );
    }
    return SavedGame(
      puzzle: SudokuPuzzle.fromJson(json['puzzle'] as Map<String, dynamic>),
      elapsed: Duration(seconds: json['elapsedSeconds'] as int),
      mistakes: json['mistakes'] as int,
      moveCount: json['moveCount'] as int,
      hintsRemaining: json['hintsRemaining'] as int,
      hintsUsed: json['hintsUsed'] as int,
    );
  }
}
