import '../../../shared/models/note.dart';
import 'statistics.dart';

enum Period { week, month, year }

DateTime _date(DateTime date, [int offset = 0]) =>
    DateTime(date.year, date.month, date.day + offset);

class Insights {
  const Insights({
    required this.period,
    required this.start,
    required this.end,
    required this.stats,
    required this.chart,
    required this.heatmap,
    required this.rated,
  });
  final Period period;
  final DateTime start, end;
  final Statistics stats;
  final int rated;
  // Missing values have no score and are never plotted as a neutral mood.
  final Map<DateTime, double?> chart;
  final Map<DateTime, int> heatmap;
  static Mood nearest(double score) => Mood.values[5 - score.round()];
}

class BuildInsights {
  const BuildInsights(this.calculate);
  final CalculateStatistics calculate;

  Insights call(Iterable<Activity> history, Period period, DateTime now) {
    final today = _date(now.toLocal());
    final monday = _date(today, 1 - today.weekday);
    final start = switch (period) {
      Period.week => monday,
      Period.month => DateTime(today.year, today.month),
      Period.year => DateTime(today.year),
    };
    final end = switch (period) {
      Period.week => _date(start, 7),
      Period.month => DateTime(today.year, today.month + 1),
      Period.year => DateTime(today.year + 1),
    };
    final cutoff = _date(today, 1);
    final items = history
        .where((item) => !item.draft && item.createdAt.isBefore(cutoff))
        .toList();
    final stats = calculate(items, now: now, start: start, end: end);
    final heatmap = {for (var i = -77; i < 7; i++) _date(monday, i): 0};
    final monthly = <int, ({int count, int sum})>{};
    var rated = 0;
    for (final item in items) {
      final date = _date(item.createdAt.toLocal());
      if (heatmap.containsKey(date)) heatmap[date] = heatmap[date]! + 1;
      final mood = item.mood;
      if (mood == null || date.isBefore(start)) continue;
      rated++;
      final previous = monthly[date.month] ?? (count: 0, sum: 0);
      monthly[date.month] = (
        count: previous.count + 1,
        sum: previous.sum + mood.score,
      );
    }
    final chart = <DateTime, double?>{};
    if (period == Period.year) {
      for (var month = 1; month <= 12; month++) {
        final bucket = monthly[month];
        chart[DateTime(start.year, month)] = bucket == null
            ? null
            : bucket.sum / bucket.count;
      }
    } else {
      for (var date = start; date.isBefore(end); date = _date(date, 1)) {
        chart[date] = stats.dailyMood[date];
      }
    }
    return Insights(
      period: period,
      start: start,
      end: end,
      stats: stats,
      chart: chart,
      heatmap: heatmap,
      rated: rated,
    );
  }
}
