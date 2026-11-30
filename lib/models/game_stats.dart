import 'difficulty.dart';

class GameStats {
  final Difficulty difficulty;
  final Duration timeElapsed;
  final int mistakes;
  final int hintsUsed;
  final DateTime completedAt;
  final bool isDailyChallenge;

  /// The day a daily puzzle belongs to; differs from [completedAt] when an
  /// earlier day is played from the calendar.
  final DateTime? dailyDate;

  const GameStats({
    required this.difficulty,
    required this.timeElapsed,
    required this.mistakes,
    required this.hintsUsed,
    required this.completedAt,
    this.isDailyChallenge = false,
    this.dailyDate,
  });

  bool get isPerfect => mistakes == 0 && hintsUsed == 0;

  /// Whether this was a daily puzzle solved on its own day (counts to streaks).
  bool get isOnTimeDaily {
    if (!isDailyChallenge) return false;
    final d = dailyDate;
    return d == null ||
        (d.year == completedAt.year &&
            d.month == completedAt.month &&
            d.day == completedAt.day);
  }

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty.name,
        'timeElapsedSeconds': timeElapsed.inSeconds,
        'mistakes': mistakes,
        'hintsUsed': hintsUsed,
        'completedAt': completedAt.toIso8601String(),
        'isDailyChallenge': isDailyChallenge,
        'dailyDate': dailyDate?.toIso8601String(),
      };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
        difficulty: Difficulty.fromString(json['difficulty'] as String),
        timeElapsed: Duration(seconds: json['timeElapsedSeconds'] as int),
        mistakes: json['mistakes'] as int,
        hintsUsed: json['hintsUsed'] as int,
        completedAt: DateTime.parse(json['completedAt'] as String),
        isDailyChallenge: json['isDailyChallenge'] as bool? ?? false,
        dailyDate: json['dailyDate'] != null
            ? DateTime.parse(json['dailyDate'] as String)
            : null,
      );
}

class StatsSummary {
  final int totalGames;
  final int losses;
  final int perfectGames;
  final int currentStreak;
  final int bestStreak;
  final Map<Difficulty, Duration> bestTimes;
  final Map<Difficulty, int> gamesPlayed;
  final Map<Difficulty, double> averageTimes;

  const StatsSummary({
    this.totalGames = 0,
    this.losses = 0,
    this.perfectGames = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.bestTimes = const {},
    this.gamesPlayed = const {},
    this.averageTimes = const {},
  });

  double get winRate =>
      totalGames + losses == 0 ? 0 : totalGames / (totalGames + losses);
}
