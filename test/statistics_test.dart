import 'package:daybook/features/insights/domain/statistics.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const streak = CurrentStreak();
  const stats = CalculateStatistics();
  final now = DateTime(2024, 3, 1, 12);
  Activity item(int day, {Mood? mood, bool draft = false, int hour = 0}) =>
      (createdAt: DateTime(2024, 3, day, hour), mood: mood, draft: draft);

  test('empty and draft-only history has no streak or average', () {
    expect(streak([], now: now), 0);
    final result = stats(
      [item(1, mood: Mood.great, draft: true)],
      now: now,
      start: DateTime(2024),
      end: DateTime(2025),
    );
    expect(result.averageMood, isNull);
    expect(result.entries, 0);
    expect(result.streak, 0);
    expect(result.dailyMood, isEmpty);
  });
  test('yesterday survives until midnight and duplicates count once across leap day', () {
    final items = [
      item(-1),
      item(0, hour: 23),
      item(0),
      item(-3),
      item(1, draft: true),
    ];
    expect(streak(items, now: now), 2);
    expect(streak(items, now: DateTime(2024, 3, 2)), 0);
    expect(streak([...items, item(1)], now: now), 3);
  });
  test('UTC instants use local dates across the year boundary', () {
    final days = [
      for (final d in [0, 1, 2, 4])
        (
          createdAt: DateTime(2026, 1, d, 0, 1).toUtc(),
          mood: null,
          draft: false,
        ),
    ];
    expect(streak(days, now: DateTime(2026, 1, 2, 1)), 3);
  });
  test(
    'period statistics distinguish entries, active days, and rated moods',
    () {
      final result = stats(
        [
          item(2),
          item(1, mood: Mood.rough),
          item(1, hour: 1, mood: Mood.great),
          item(0, mood: Mood.good),
          item(-1, mood: Mood.low),
          item(3, mood: Mood.great),
          item(1, mood: Mood.low, draft: true),
        ],
        now: now,
        start: DateTime(2024, 2, 29),
        end: DateTime(2024, 3, 3),
      );
      expect(result.entries, 4);
      expect(result.writingDays, 3);
      expect(result.streak, 3);
      expect(result.averageMood, closeTo(10 / 3, 0.00001));
      expect(result.dailyMood, {
        DateTime(2024, 2, 29): 4.0,
        DateTime(2024, 3, 1): 3.0,
      });
    },
  );
}
