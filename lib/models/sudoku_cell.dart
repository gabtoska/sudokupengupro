/// One immutable board cell.
///
/// A cell is either a *given* (part of the puzzle), a *hint* (revealed for the
/// player), or player-owned. Givens and hints are locked against edits.
class SudokuCell {
  final int row;
  final int col;
  final int? givenValue;
  final int? userValue;
  final Set<int> notes;
  final bool isError;
  final bool isHint;

  const SudokuCell({
    required this.row,
    required this.col,
    this.givenValue,
    this.userValue,
    this.notes = const {},
    this.isError = false,
    this.isHint = false,
  });

  int get index => row * 9 + col;
  int get box => (row ~/ 3) * 3 + (col ~/ 3);
  int? get value => givenValue ?? userValue;
  bool get isGiven => givenValue != null;
  bool get isLocked => isGiven || isHint;
  bool get isEmpty => value == null;

  SudokuCell copyWith({
    int? userValue,
    Set<int>? notes,
    bool? isError,
    bool? isHint,
    bool clearUserValue = false,
  }) {
    return SudokuCell(
      row: row,
      col: col,
      givenValue: givenValue,
      userValue: clearUserValue ? null : (userValue ?? this.userValue),
      notes: Set.unmodifiable(notes ?? this.notes),
      isError: isError ?? this.isError,
      isHint: isHint ?? this.isHint,
    );
  }

  Map<String, dynamic> toJson() => {
        'row': row,
        'col': col,
        'givenValue': givenValue,
        'userValue': userValue,
        'notes': notes.toList(),
        'isError': isError,
        'isHint': isHint,
      };

  factory SudokuCell.fromJson(Map<String, dynamic> json) {
    final given = json['givenValue'] as int?;
    return SudokuCell(
      row: json['row'] as int,
      col: json['col'] as int,
      givenValue: given,
      // Older saves could hold both values after undoing a hint, which locked
      // a wrong number in place. The given is always the correct one.
      userValue: given != null ? null : json['userValue'] as int?,
      notes: Set.unmodifiable((json['notes'] as List).cast<int>()),
      isError: given == null && (json['isError'] as bool? ?? false),
      isHint: json['isHint'] as bool? ?? false,
    );
  }
}
