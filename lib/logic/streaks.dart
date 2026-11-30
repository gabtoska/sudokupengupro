/// Calendar helpers. Days are compared as UTC midnights so daylight-saving
/// changes can never make a day 23 or 25 hours long.
DateTime dayOf(DateTime d) => DateTime.utc(d.year, d.month, d.day);

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
    '-${d.day.toString().padLeft(2, '0')}';

({int current, int best}) computeStreaks(
  Iterable<DateTime> days, {
  required DateTime today,
}) {
  final set = days.map(dayOf).toSet();
  if (set.isEmpty) return (current: 0, best: 0);

  var best = 0, run = 0;
  DateTime? previous;
  for (final day in set.toList()..sort()) {
    run = previous != null && day.difference(previous).inDays == 1 ? run + 1 : 1;
    if (run > best) best = run;
    previous = day;
  }

  // Today not being done yet doesn't break the streak.
  var cursor = dayOf(today);
  if (!set.contains(cursor)) cursor = cursor.subtract(const Duration(days: 1));
  var current = 0;
  while (set.contains(cursor)) {
    current++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return (current: current, best: best);
}
