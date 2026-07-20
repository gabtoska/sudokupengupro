import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';

class StatsNotifier extends Notifier<List<GameStats>> {
  late final StorageService _storage;

  @override
  List<GameStats> build() {
    _storage = ref.read(storageServiceProvider);
    return _storage.loadAllStats();
  }

  Future<void> addGameStats(GameStats stats) async {
    await _storage.addGameStats(stats);
    state = [...state, stats];
  }

  Future<void> clearAllStats() async {
    await _storage.clearAllStats();
    state = [];
  }

  StatsSummary getSummary() {
    final allStats = state;
    if (allStats.isEmpty) return StatsSummary.empty();

    final bestTimes = <Difficulty, Duration>{};
    final gamesPlayed = <Difficulty, int>{};
    final totalTime = <Difficulty, int>{};
    final dailyDates = <String>[];

    for (final stat in allStats) {
      gamesPlayed[stat.difficulty] = (gamesPlayed[stat.difficulty] ?? 0) + 1;
      totalTime[stat.difficulty] =
          (totalTime[stat.difficulty] ?? 0) + stat.timeElapsed.inSeconds;

      final currentBest = bestTimes[stat.difficulty];
      if (currentBest == null || stat.timeElapsed < currentBest) {
        bestTimes[stat.difficulty] = stat.timeElapsed;
      }

      if (stat.isDailyChallenge) {
        dailyDates.add(stat.completedAt.toIso8601String().substring(0, 10));
      }
    }

    final averageTimes = <Difficulty, double>{};
    for (final d in Difficulty.values) {
      final played = gamesPlayed[d] ?? 0;
      if (played > 0) {
        averageTimes[d] = (totalTime[d] ?? 0) / played;
      }
    }

    dailyDates.sort();
    int currentStreak = 0;
    int bestStreak = 0;
    int tempStreak = 0;
    String? lastDate;

    for (final dateStr in dailyDates.reversed) {
      final date = DateTime.parse(dateStr);
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));

      if (lastDate == null) {
        if (dateStr == today.toIso8601String().substring(0, 10) ||
            dateStr == yesterday.toIso8601String().substring(0, 10)) {
          tempStreak = 1;
          currentStreak = 1;
        }
      } else {
        final prevDate = DateTime.parse(lastDate);
        final diff = prevDate.difference(date).inDays;
        if (diff == 1) {
          tempStreak++;
          if (currentStreak == tempStreak - 1) currentStreak = tempStreak;
        } else if (diff == 0) {
          // same day, skip
        } else {
          tempStreak = 0;
        }
      }
      bestStreak = bestStreak > tempStreak ? bestStreak : tempStreak;
      lastDate = dateStr;
    }

    return StatsSummary(
      totalGames: allStats.length,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      bestTimes: bestTimes,
      gamesPlayed: gamesPlayed,
      averageTimes: averageTimes,
    );
  }
}

final statsProvider =
    NotifierProvider<StatsNotifier, List<GameStats>>(StatsNotifier.new);
