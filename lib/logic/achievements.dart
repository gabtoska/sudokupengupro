import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/difficulty.dart';
import '../models/game_stats.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int goal;
  final int progress;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.goal,
    required this.progress,
  });

  bool get unlocked => progress >= goal;
  double get fraction => progress / goal;
}

/// Achievements are derived from the game history, so there is no separate
/// unlock state that could drift out of sync with it.
List<Achievement> achievementsFor(List<GameStats> games, StatsSummary summary) {
  Achievement make(String id, String title, String description, IconData icon,
          int goal, int progress) =>
      Achievement(
        id: id,
        title: title,
        description: description,
        icon: icon,
        goal: goal,
        progress: math.min(progress, goal),
      );
  int count(bool Function(GameStats) test) => games.where(test).length;
  bool under(GameStats g, Difficulty d, int minutes) =>
      g.difficulty == d && g.timeElapsed < Duration(minutes: minutes);

  return [
    make('first', 'First Steps', 'Solve your first puzzle',
        Icons.egg_alt_rounded, 1, games.length),
    make('ten', 'Finding Your Feet', 'Solve 10 puzzles',
        Icons.directions_walk_rounded, 10, games.length),
    make('fifty', 'Emperor', 'Solve 50 puzzles',
        Icons.workspace_premium_rounded, 50, games.length),
    make('perfect', 'Ice Cold', 'Win with no mistakes or hints',
        Icons.ac_unit_rounded, 1, summary.perfectGames),
    make('perfect10', 'Glacier Mind', 'Win 10 perfect games',
        Icons.auto_awesome_rounded, 10, summary.perfectGames),
    make('quick', 'Belly Slide', 'Solve Easy in under 5 minutes',
        Icons.bolt_rounded, 1, count((g) => under(g, Difficulty.easy, 5))),
    make('rapid', 'Rapid Waters', 'Solve Hard in under 15 minutes',
        Icons.waves_rounded, 1, count((g) => under(g, Difficulty.hard, 15))),
    make('expert', 'Summit', 'Solve an Expert puzzle', Icons.landscape_rounded,
        1, count((g) => g.difficulty == Difficulty.expert)),
    make('all', 'Explorer', 'Solve every difficulty', Icons.explore_rounded, 4,
        summary.gamesPlayed.length),
    make('streak3', 'Warming Up', 'Reach a 3 day streak',
        Icons.local_fire_department_rounded, 3, summary.bestStreak),
    make('streak7', 'Week on Ice', 'Reach a 7 day streak',
        Icons.calendar_month_rounded, 7, summary.bestStreak),
    make('streak30', 'Polar Month', 'Reach a 30 day streak',
        Icons.public_rounded, 30, summary.bestStreak),
  ];
}
