enum Difficulty {
  easy('Easy', 40, 3),
  medium('Medium', 48, 5),
  hard('Hard', 54, 3),
  expert('Expert', 58, 1);

  final String label;
  final int cellsToRemove;
  final int maxHints;

  const Difficulty(this.label, this.cellsToRemove, this.maxHints);

  static Difficulty fromString(String value) {
    return Difficulty.values.firstWhere(
      (d) => d.name == value,
      orElse: () => Difficulty.easy,
    );
  }
}
