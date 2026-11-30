import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/streaks.dart';
import '../models/difficulty.dart';
import '../models/game_stats.dart';
import '../services/storage_service.dart';
import 'settings_provider.dart';

class StatsNotifier extends Notifier<List<GameStats>> {
  late StorageService _storage;

  @override
  List<GameStats> build() {
    _storage = ref.read(storageServiceProvider);
    return _storage.loadAllStats();
  }

  Future<void> addGameStats(GameStats stats) async {
    state = [...state, stats];
    await _storage.saveAllStats(state);
  }

  void recordLoss() => _storage.setLosses(_storage.losses + 1);

  Future<void> clearAllStats() async {
    await _storage.clearAllStats();
    state = [];
  }

  StatsSummary getSummary() =>
      summarize(state, losses: _storage.losses, today: DateTime.now());
}

StatsSummary summarize(
  List<GameStats> games, {
  required DateTime today,
  int losses = 0,
}) {
  final best = <Difficulty, Duration>{};
  final played = <Difficulty, int>{};
  final total = <Difficulty, int>{};
  for (final g in games) {
    played.update(g.difficulty, (n) => n + 1, ifAbsent: () => 1);
    total.update(g.difficulty, (n) => n + g.timeElapsed.inSeconds,
        ifAbsent: () => g.timeElapsed.inSeconds);
    final b = best[g.difficulty];
    if (b == null || g.timeElapsed < b) best[g.difficulty] = g.timeElapsed;
  }
  final streaks = computeStreaks(
    games.where((g) => g.isOnTimeDaily).map((g) => g.completedAt),
    today: today,
  );
  return StatsSummary(
    totalGames: games.length,
    losses: losses,
    perfectGames: games.where((g) => g.isPerfect).length,
    currentStreak: streaks.current,
    bestStreak: streaks.best,
    bestTimes: best,
    gamesPlayed: played,
    averageTimes: {for (final d in played.keys) d: total[d]! / played[d]!},
  );
}

final statsProvider =
    NotifierProvider<StatsNotifier, List<GameStats>>(StatsNotifier.new);
