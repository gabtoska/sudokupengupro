class SudokuCell {
  final int row;
  final int col;
  final int? givenValue;
  int? userValue;
  Set<int> notes;
  bool isError;

  int get index => row * 9 + col;
  int get box => (row ~/ 3) * 3 + (col ~/ 3);
  int? get value => userValue ?? givenValue;
  bool get isGiven => givenValue != null;
  bool get isEmpty => value == null;
  bool get hasNotes => notes.isNotEmpty && value == null;

  SudokuCell({
    required this.row,
    required this.col,
    this.givenValue,
    this.userValue,
    Set<int>? notes,
    this.isError = false,
  }) : notes = notes ?? {};

  SudokuCell copyWith({
    int? givenValue,
    int? userValue,
    Set<int>? notes,
    bool? isError,
    bool clearUserValue = false,
  }) {
    return SudokuCell(
      row: row,
      col: col,
      givenValue: givenValue ?? this.givenValue,
      userValue: clearUserValue ? null : (userValue ?? this.userValue),
      notes: notes ?? Set<int>.from(this.notes),
      isError: isError ?? this.isError,
    );
  }

  Map<String, dynamic> toJson() => {
        'row': row,
        'col': col,
        'givenValue': givenValue,
        'userValue': userValue,
        'notes': notes.toList(),
        'isError': isError,
      };

  factory SudokuCell.fromJson(Map<String, dynamic> json) => SudokuCell(
        row: json['row'] as int,
        col: json['col'] as int,
        givenValue: json['givenValue'] as int?,
        userValue: json['userValue'] as int?,
        notes: (json['notes'] as List).map((e) => e as int).toSet(),
        isError: json['isError'] as bool? ?? false,
      );
}
