import 'difficulty.dart';

class GameStats {
  final Difficulty difficulty;
  final Duration timeElapsed;
  final int mistakes;
  final int hintsUsed;
  final DateTime completedAt;
  final bool isDailyChallenge;

  GameStats({
    required this.difficulty,
    required this.timeElapsed,
    required this.mistakes,
    required this.hintsUsed,
    required this.completedAt,
    this.isDailyChallenge = false,
  });

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty.name,
        'timeElapsedSeconds': timeElapsed.inSeconds,
        'mistakes': mistakes,
        'hintsUsed': hintsUsed,
        'completedAt': completedAt.toIso8601String(),
        'isDailyChallenge': isDailyChallenge,
      };

  factory GameStats.fromJson(Map<String, dynamic> json) => GameStats(
        difficulty: Difficulty.fromString(json['difficulty'] as String),
        timeElapsed: Duration(seconds: json['timeElapsedSeconds'] as int),
        mistakes: json['mistakes'] as int,
        hintsUsed: json['hintsUsed'] as int,
        completedAt: DateTime.parse(json['completedAt'] as String),
        isDailyChallenge: json['isDailyChallenge'] as bool? ?? false,
      );
}

class StatsSummary {
  final int totalGames;
  final int currentStreak;
  final int bestStreak;
  final Map<Difficulty, Duration> bestTimes;
  final Map<Difficulty, int> gamesPlayed;
  final Map<Difficulty, double> averageTimes;

  StatsSummary({
    required this.totalGames,
    required this.currentStreak,
    required this.bestStreak,
    required this.bestTimes,
    required this.gamesPlayed,
    required this.averageTimes,
  });

  factory StatsSummary.empty() => StatsSummary(
        totalGames: 0,
        currentStreak: 0,
        bestStreak: 0,
        bestTimes: {},
        gamesPlayed: {},
        averageTimes: {},
      );
}
