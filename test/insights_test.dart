import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/insights/domain/insights.dart';
import 'package:daybook/features/insights/domain/statistics.dart';
import 'package:daybook/features/insights/presentation/insights_cubit.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const build = BuildInsights(CalculateStatistics());
  Activity item(DateTime date, [Mood? mood, bool draft = false]) =>
      (createdAt: date, mood: mood, draft: draft);
  test('week crosses year boundary and leaves unrecorded moods empty', () {
    final now = DateTime(2025, 1, 2, 12);
    final data = build(
      [
        item(DateTime(2024, 12, 29)),
        item(DateTime(2024, 12, 30), Mood.great),
        item(DateTime(2024, 12, 30, 20).toUtc(), Mood.rough),
        item(DateTime(2024, 12, 31)),
        item(DateTime(2025), Mood.low, true),
        item(DateTime(2025, 1, 3), Mood.good),
      ],
      Period.week,
      now,
    );
    expect(data.start, DateTime(2024, 12, 30));
    expect(data.end, DateTime(2025, 1, 6));
    expect(data.stats.entries, 3);
    expect(data.stats.writingDays, 2);
    expect(data.rated, 2);
    expect(data.chart.values, [3, null, null, null, null, null, null]);
    expect(data.heatmap, hasLength(84));
    expect(data.heatmap.keys.first, DateTime(2024, 10, 14));
    expect(data.heatmap.keys.last, DateTime(2025, 1, 5));
    expect(data.heatmap[data.start], 2);
    expect(data.heatmap[DateTime(2025)], 0);
    expect(data.heatmap[DateTime(2025, 1, 3)], 0);
  });
  test(
    'February includes leap day and annual points weight every rated entry',
    () {
      final now = DateTime(2024, 2, 29);
      final items = [
        item(DateTime(2023, 12, 31), Mood.low),
        item(DateTime(2024), Mood.okay),
        item(DateTime(2024, 2), Mood.great),
        item(DateTime(2024, 2), Mood.great),
        item(now, Mood.rough),
        item(now),
      ];
      final month = build(items, Period.month, now);
      final year = build(items, Period.year, now);
      expect(month.chart, hasLength(29));
      expect(month.stats.entries, 4);
      expect(month.stats.averageMood, closeTo(11 / 3, 0.001));
      expect(year.chart, hasLength(12));
      expect(year.chart[DateTime(2024, 2)], closeTo(11 / 3, 0.001));
      expect(year.chart[DateTime(2024, 3)], isNull);
      expect(year.stats.entries, 5);
      expect(year.stats.averageMood, 3.5);
      expect(month.heatmap, year.heatmap);
      expect(month.stats.streak, year.stats.streak);
    },
  );
  test('twelve full week columns stop at the start boundary', () {
    final monday = DateTime(2026, 3, 9);
    final first = DateTime(2026, 3, 9 - 77);
    final data = build(
      [item(first), item(DateTime(2026, 3, 9 - 78)), item(monday, null, true)],
      Period.week,
      monday,
    );
    expect(data.heatmap.values.reduce((a, b) => a + b), 1);
    expect(data.heatmap[first], 1);
    expect(data.stats.entries, 0);
    expect(data.stats.averageMood, isNull);
    expect(data.chart.values.nonNulls, isEmpty);
  });
  test('live updates omit drafts and locked records and preserve the selected range', () async {
    final db = DaybookDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = JournalRepository(db);
    final cubit = InsightsCubit(repo, build);
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((s) => s.data != null);
    cubit.select(Period.year);
    final updated = cubit.stream.firstWhere((s) => s.data?.stats.entries == 1);
    final id = await repo.save(
      title: '',
      body: 'Sample',
      color: NoteColor.mint,
      mood: Mood.good,
    );
    expect((await updated).data!.period, Period.year);
    await repo.save(
      title: '',
      body: 'Sample',
      color: NoteColor.blue,
      draft: true,
    );
    final hidden = cubit.stream.firstWhere((s) => s.data?.stats.entries == 0);
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      const EntriesCompanion(isLocked: Value(true)),
    );
    expect((await hidden).data!.rated, 0);
  });
}
