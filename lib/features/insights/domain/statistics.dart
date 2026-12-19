import '../../../shared/models/note.dart';

typedef Activity = ({DateTime createdAt, Mood? mood, bool draft});

/// Map local dates onto UTC midnights so DST never changes the day spacing.
DateTime _day(DateTime instant) {
  final local = instant.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

class CurrentStreak {
  const CurrentStreak();
  int call(Iterable<Activity> items, {required DateTime now}) {
    final days = {
      for (final item in items)
        if (!item.draft) _day(item.createdAt),
    };
    const step = Duration(days: 1);
    var cursor = _day(now);
    if (!days.contains(cursor)) cursor = cursor.subtract(step);
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(step);
    }
    return streak;
  }
}

typedef Statistics = ({
  int streak,
  int entries,
  int writingDays,
  double? averageMood,
  Map<DateTime, double> dailyMood,
});

class CalculateStatistics {
  const CalculateStatistics();

  /// Streak uses all history. Period totals use [start] inclusive, [end] exclusive.
  /// Missing moods are excluded, with rough = 1 through great = 5.
  Statistics call(
    Iterable<Activity> history, {
    required DateTime now,
    required DateTime start,
    required DateTime end,
  }) {
    if (!start.isBefore(end)) {
      throw ArgumentError('Invalid statistics interval');
    }
    final items = history.toList();
    final totals = <DateTime, ({int sum, int count})>{};
    var entries = 0, sum = 0, rated = 0;
    for (final item in items) {
      if (item.draft ||
          item.createdAt.isBefore(start) ||
          !item.createdAt.isBefore(end)) {
        continue;
      }
      entries++;
      final local = item.createdAt.toLocal();
      final date = DateTime(local.year, local.month, local.day);
      final previous = totals[date] ?? (sum: 0, count: 0);
      final score = switch (item.mood) {
        Mood.great => 5,
        Mood.good => 4,
        Mood.okay => 3,
        Mood.low => 2,
        Mood.rough => 1,
        null => 0,
      };
      final weight = score == 0 ? 0 : 1;
      sum += score;
      rated += weight;
      totals[date] = (
        sum: previous.sum + score,
        count: previous.count + weight,
      );
    }
    return (
      streak: const CurrentStreak()(items, now: now),
      entries: entries,
      writingDays: totals.length,
      averageMood: rated == 0 ? null : sum / rated,
      dailyMood: Map.unmodifiable({
        for (final date in totals.keys.toList()..sort())
          if (totals[date]!.count > 0)
            date: totals[date]!.sum / totals[date]!.count,
      }),
    );
  }
}
