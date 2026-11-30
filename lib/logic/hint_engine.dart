import '../models/sudoku_puzzle.dart';

/// A suggested next move with the reasoning behind it.
class SudokuHint {
  final String technique;
  final String explanation;
  final int cell;
  final int value;

  /// Cells that justify the move, highlighted on the board.
  final Set<int> related;

  const SudokuHint({
    required this.technique,
    required this.explanation,
    required this.cell,
    required this.value,
    this.related = const {},
  });
}

typedef _Step = ({String name, String text, Set<int> cells});

/// Finds the easiest logical next move, the way a person would look for it.
class HintEngine {
  HintEngine._();

  static final List<List<int>> _rows = [
    for (var r = 0; r < 9; r++) [for (var c = 0; c < 9; c++) r * 9 + c],
  ];
  static final List<List<int>> _cols = [
    for (var c = 0; c < 9; c++) [for (var r = 0; r < 9; r++) r * 9 + c],
  ];
  static final List<List<int>> _boxes = [
    for (var b = 0; b < 9; b++)
      [
        for (var k = 0; k < 9; k++)
          ((b ~/ 3) * 3 + k ~/ 3) * 9 + (b % 3) * 3 + k % 3,
      ],
  ];
  static final List<({String name, List<int> cells})> units = [
    for (var i = 0; i < 9; i++) (name: 'box ${i + 1}', cells: _boxes[i]),
    for (var i = 0; i < 9; i++) (name: 'row ${i + 1}', cells: _rows[i]),
    for (var i = 0; i < 9; i++) (name: 'column ${i + 1}', cells: _cols[i]),
  ];

  static int _box(int i) => (i ~/ 27) * 3 + (i % 9) ~/ 3;

  static final List<Set<int>> _peers = [
    for (var i = 0; i < 81; i++)
      {..._rows[i ~/ 9], ..._cols[i % 9], ..._boxes[_box(i)]}..remove(i),
  ];

  static Set<int> peersOf(int i) => _peers[i];

  static String cellName(int i) => 'row ${i ~/ 9 + 1}, column ${i % 9 + 1}';

  /// Candidates from the basic rules, for every empty cell. Unless
  /// [trustEntries] is set, values that contradict the solution are ignored.
  static Map<int, Set<int>> candidates(
    SudokuPuzzle puzzle, {
    bool trustEntries = false,
  }) {
    final out = <int, Set<int>>{};
    for (var i = 0; i < 81; i++) {
      if (puzzle.cells[i].value != null) continue;
      final set = {1, 2, 3, 4, 5, 6, 7, 8, 9};
      for (final p in peersOf(i)) {
        final v = puzzle.cells[p].value;
        if (trustEntries || v == puzzle.solutionAt(p)) set.remove(v);
      }
      out[i] = set;
    }
    return out;
  }

  static SudokuHint? find(SudokuPuzzle puzzle) {
    // A wrong entry comes first: no deduction is safe while it stands.
    for (final cell in puzzle.cells) {
      final correct = puzzle.solutionAt(cell.index);
      if (!cell.isLocked && cell.value != null && cell.value != correct) {
        return SudokuHint(
          technique: 'Fix a mistake',
          explanation: "The ${cell.value} in ${cellName(cell.index)} can't "
              'stay there. That cell should be $correct.',
          cell: cell.index,
          value: correct,
        );
      }
    }

    final cands = candidates(puzzle);
    if (cands.isEmpty) return null;

    final direct = _single(puzzle, cands);
    if (direct != null) return direct;

    // Rule out candidates one deduction at a time until a single appears.
    for (var steps = 1; steps <= 60; steps++) {
      final step = _lockedCandidates(cands) ?? _nakedPair(cands);
      if (step == null) break;
      final single = _single(puzzle, cands);
      if (single != null) {
        final lead = steps == 1
            ? step.text
            : 'This takes $steps deductions. The last one: ${step.text}';
        return SudokuHint(
          technique: step.name,
          explanation: '$lead That pins down ${single.value} in '
              '${cellName(single.cell)}.',
          cell: single.cell,
          value: single.value,
          related: step.cells,
        );
      }
    }

    final cell = cands.keys.reduce(
        (a, b) => cands[b]!.length < cands[a]!.length ? b : a);
    final value = puzzle.solutionAt(cell);
    return SudokuHint(
      technique: 'A helping flipper',
      explanation: 'The next deduction needs an advanced technique, so '
          "here's the answer: ${cellName(cell)} is $value.",
      cell: cell,
      value: value,
    );
  }

  static SudokuHint? _single(SudokuPuzzle puzzle, Map<int, Set<int>> cands) {
    for (final unit in units) {
      final open = unit.cells.where(cands.containsKey).toList();
      if (open.length == 1 && cands[open.single]!.length == 1) {
        final v = cands[open.single]!.single;
        return SudokuHint(
          technique: 'Last cell',
          explanation: 'Only one cell is empty in ${unit.name}, and $v is the '
              'number still missing.',
          cell: open.single,
          value: v,
          related: unit.cells.toSet()..remove(open.single),
        );
      }
    }
    for (final unit in units) {
      for (var v = 1; v <= 9; v++) {
        final spots =
            unit.cells.where((i) => cands[i]?.contains(v) ?? false).toList();
        if (spots.length != 1) continue;
        return SudokuHint(
          technique: 'Hidden single',
          explanation: 'In ${unit.name}, ${cellName(spots.single)} is the only '
              'place a $v can go.',
          cell: spots.single,
          value: v,
          related: unit.cells.toSet()..remove(spots.single),
        );
      }
    }
    for (final MapEntry(key: cell, value: options) in cands.entries) {
      if (options.length != 1) continue;
      final v = options.single;
      return SudokuHint(
        technique: 'Naked single',
        explanation: 'Every other number is ruled out for ${cellName(cell)}. '
            'Only $v fits.',
        cell: cell,
        value: v,
        related:
            peersOf(cell).where((i) => puzzle.cells[i].value != null).toSet(),
      );
    }
    return null;
  }

  /// All places for a digit in one unit lie in a second unit too, so the digit
  /// can be removed from the rest of that second unit.
  static _Step? _lockedCandidates(Map<int, Set<int>> cands) {
    for (final a in units) {
      for (var v = 1; v <= 9; v++) {
        final spots =
            a.cells.where((i) => cands[i]?.contains(v) ?? false).toList();
        if (spots.length < 2 || spots.length > 3) continue;
        for (final b in units) {
          if (identical(a, b) || !spots.every(b.cells.contains)) continue;
          final hit = b.cells
              .where((i) =>
                  !a.cells.contains(i) && (cands[i]?.contains(v) ?? false))
              .toList();
          if (hit.isEmpty) continue;
          for (final i in hit) {
            cands[i]!.remove(v);
          }
          return (
            name: 'Locked candidates',
            text: 'In ${a.name}, every possible $v is also in ${b.name}, so $v '
                'can be ruled out elsewhere in ${b.name}.',
            cells: spots.toSet(),
          );
        }
      }
    }
    return null;
  }

  static _Step? _nakedPair(Map<int, Set<int>> cands) {
    for (final unit in units) {
      final twos = unit.cells.where((i) => cands[i]?.length == 2).toList();
      for (var x = 0; x < twos.length; x++) {
        for (var y = x + 1; y < twos.length; y++) {
          final pair = cands[twos[x]]!.toSet();
          if (!pair.containsAll(cands[twos[y]]!)) continue;
          final hit = unit.cells
              .where((i) =>
                  i != twos[x] &&
                  i != twos[y] &&
                  (cands[i]?.any(pair.contains) ?? false))
              .toList();
          if (hit.isEmpty) continue;
          for (final i in hit) {
            cands[i]!.removeAll(pair);
          }
          final sorted = pair.toList()..sort();
          return (
            name: 'Naked pair',
            text: 'In ${unit.name}, two cells can only hold ${sorted[0]} and '
                '${sorted[1]}, so no other cell there can use them.',
            cells: {twos[x], twos[y]},
          );
        }
      }
    }
    return null;
  }
}
