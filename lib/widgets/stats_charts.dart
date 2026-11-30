import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/game_stats.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/layout.dart';
import '../utils/format.dart';

TextStyle _axisStyle(BuildContext context) => TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppTheme.textSecondary(Theme.of(context).brightness),
    );

const _hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

Duration _duration(BuildContext context) =>
    reduceMotion(context) ? Duration.zero : AppDurations.medium;

/// Solve time of the last games of one difficulty, oldest to newest.
class SolveTimeChart extends StatelessWidget {
  final List<GameStats> games;
  final Color color;

  const SolveTimeChart({super.key, required this.games, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final spots = [
      for (final (i, g) in games.indexed)
        FlSpot(i.toDouble(), g.timeElapsed.inSeconds / 60),
    ];
    final top = spots.map((s) => s.y).reduce(math.max);
    final step = _niceStep(top);
    final times = games.map((g) => formatClock(g.timeElapsed)).join(', ');
    return Semantics(
      label: 'Solve times, oldest first: $times',
      excludeSemantics: true,
      child: LineChart(
        duration: _duration(context),
        LineChartData(
          minY: 0,
          maxY: (top / step).ceil() * step,
          minX: 0,
          maxX: math.max(1, spots.length - 1).toDouble(),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: AppTheme.border(b), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: _hidden,
            rightTitles: _hidden,
            bottomTitles: _hidden,
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: step,
                getTitlesWidget: (v, _) => Text(
                  v == 0 ? '0' : formatClock(Duration(seconds: (v * 60).round())),
                  textScaler: TextScaler.noScaling,
                  style: _axisStyle(context),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.onSurface,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touched) => [
                for (final t in touched)
                  LineTooltipItem(
                    '${formatClock(games[t.spotIndex].timeElapsed)}\n'
                    '${DateFormat.MMMd().format(games[t.spotIndex].completedAt)}',
                    TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.surface(b),
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: color,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4,
                  color: color,
                  strokeWidth: 2,
                  strokeColor: AppTheme.surface(b),
                ),
              ),
              belowBarData:
                  BarAreaData(show: true, color: color.withValues(alpha: 0.08)),
            ),
          ],
        ),
      ),
    );
  }

  static double _niceStep(double max) {
    for (final s in [0.25, 0.5, 1.0, 2.0, 5.0, 10.0, 15.0, 30.0, 60.0]) {
      if (max / s <= 4) return s;
    }
    return 120;
  }
}

/// Puzzles solved on each of the last seven days.
class ActivityChart extends StatelessWidget {
  final List<GameStats> games;
  final DateTime today;

  const ActivityChart({super.key, required this.games, required this.today});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = theme.brightness;
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    final counts = [
      for (final d in days)
        games.where((g) => DateUtils.isSameDay(g.completedAt, d)).length,
    ];
    final top = math.max(2, counts.reduce(math.max));
    return Semantics(
      label: [
        for (final (i, d) in days.indexed)
          '${DateFormat.EEEE().format(d)} ${counts[i]}',
      ].join(', '),
      excludeSemantics: true,
      child: BarChart(
        duration: _duration(context),
        BarChartData(
          maxY: top * 1.2,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(
            show: true,
            border: Border(bottom: BorderSide(color: AppTheme.border(b))),
          ),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            topTitles: _hidden,
            rightTitles: _hidden,
            leftTitles: _hidden,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat.E().format(days[v.toInt()]),
                    textScaler: TextScaler.noScaling,
                    style: _axisStyle(context),
                  ),
                ),
              ),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: false,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.transparent,
              tooltipPadding: EdgeInsets.zero,
              tooltipMargin: 2,
              getTooltipItem: (_, _, rod, _) => rod.toY == 0
                  ? null
                  : BarTooltipItem(
                      '${rod.toY.toInt()}',
                      _axisStyle(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
            ),
          ),
          barGroups: [
            for (final (i, n) in counts.indexed)
              BarChartGroupData(
                x: i,
                showingTooltipIndicators: n == 0 ? const [] : const [0],
                barRods: [
                  BarChartRodData(
                    toY: n.toDouble(),
                    width: 18,
                    color: theme.colorScheme.primary,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
