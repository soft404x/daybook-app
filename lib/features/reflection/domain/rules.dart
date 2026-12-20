import 'package:intl/intl.dart';

import '../../../app/l10n/strings.dart';
import '../../../app/l10n/strings_en.dart';
import '../../../app/l10n/strings_km.dart';
import '../../../core/db/database.dart';
import 'reflection_engine.dart';

Strings language(Iterable<Entry> entries) =>
    entries.any((e) => khmer(content(e))) ? StringsKm() : StringsEn();

double mean(Iterable<int> values) =>
    values.reduce((a, b) => a + b) / values.length;

/// Average mood for each weekday that has one, brightest first.
List<(int, double)> weekdayMoods(Iterable<Entry> rows) {
  final days = <int, List<int>>{};
  for (final e in rows) {
    if (e.mood != null) {
      (days[e.createdAt.toLocal().weekday] ??= []).add(e.mood!.score);
    }
  }
  return [for (final d in days.entries) (d.key, mean(d.value))]
    ..sort((a, b) => b.$2.compareTo(a.$2));
}

String weekdayName(Strings s, int weekday) =>
    DateFormat.EEEE(s.localeName).format(DateTime(2024, 1, weekday));

String dayPart(Strings s, DateTime time) => switch (time.toLocal().hour) {
  >= 5 && < 12 => s.factMorning,
  >= 12 && < 17 => s.factAfternoon,
  >= 17 && < 21 => s.factEvening,
  _ => s.factNight,
};

/// Average mood of the earlier and later half of the rated entries, or null
/// when there are too few ratings or the change is too small to mention.
(double, double)? moodShift(Iterable<Entry> rows) {
  final ordered = [...rows]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final moods = [for (final e in ordered) ?e.mood?.score];
  if (moods.length < 4) return null;
  final half = moods.length ~/ 2;
  final from = mean(moods.take(half));
  final to = mean(moods.skip(moods.length - half));
  return (to - from).abs() < 0.5 ? null : (from, to);
}

class RuleBasedEngine implements ReflectionEngine {
  RuleBasedEngine({this.tags});
  final Future<List<String>> Function(int id)? tags;
  @override
  Future<bool> get isReady async => true;

  Future<Map<String, int>> topics(List<Entry> entries) async {
    const ignore = {
      'this',
      'that',
      'there',
      'their',
      'they',
      'what',
      'with',
      'have',
      'today',
      'just',
      'about',
      'after',
      'before',
      'from',
      'felt',
      'really',
      'been',
      'very',
      'when',
      'went',
      'like',
      'some',
      'were',
      'back',
      'more',
      'than',
      'will',
      'would',
      'could',
      'into',
      'your',
      'them',
      'then',
      'only',
      'because',
      'much',
      'again',
      'also',
      'even',
      'still',
      'doing',
      'made',
      'getting',
      'want',
      'need',
      'good',
      'nice',
      'time',
    };
    final counts = <String, int>{};
    for (final e in entries) {
      final words = {
        if (tags != null && e.id > 0)
          for (final tag in await tags!(e.id)) tag.toLowerCase(),
        for (final m in RegExp(
          r'\b[a-z]{4,24}\b',
        ).allMatches(content(e).toLowerCase()))
          m[0]!,
      };
      for (final word in words) {
        if (ignore.contains(word) ||
            word.length > 28 ||
            danger(word) ||
            khmer(word) != khmer(content(e))) {
          continue;
        }
        counts.update(word, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return counts;
  }

  @override
  Future<EntryReflection> reflectOnEntry(Entry entry) async {
    final s = language([entry]);
    if (danger(content(entry))) return EntryReflection(s.careBody, '');
    final score = entry.mood?.score ?? 3;
    if (score <= 2) return EntryReflection(s.quietNote, s.lightStep);
    if (score >= 4) return EntryReflection(s.brightNote, s.repeatJoy);
    final topic = (await topics([entry])).keys.firstOrNull;
    return EntryReflection(
      topic == null ? s.plainNote : s.noticed(topic),
      s.detailStep,
    );
  }

  @override
  Future<List<WeeklyInsight>> weeklyInsights(List<Entry> week) async {
    final rows = week.where((e) => !e.draft && !e.isLocked).toList();
    if (rows.isEmpty) return [];
    final s = language(rows);
    if (rows.any((e) => danger(content(e)))) {
      return [WeeklyInsight(InsightType.idea, s.careTitle, s.careBody, '')];
    }
    final cards = <WeeklyInsight>[];
    final moods = [for (final e in rows) ?e.mood?.score];
    final ranked = weekdayMoods(rows);
    final count = s.weekCount(s.entryCount(rows.length));
    final score = NumberFormat('0.0', s.localeName);
    final avg = moods.isEmpty ? null : score.format(mean(moods));
    if (ranked.length > 1 && ranked.first.$2 != ranked.last.$2) {
      final best = weekdayName(s, ranked.first.$1);
      cards.add(
        WeeklyInsight(
          InsightType.pattern,
          s.bestDay(best),
          s.moodRange(best, avg!, weekdayName(s, ranked.last.$1)),
          s.repeatJoy,
        ),
      );
    }
    cards.add(
      WeeklyInsight(
        InsightType.win,
        count,
        avg == null || cards.isNotEmpty
            ? s.winBody
            : '${s.moodAverage(avg)} ${s.winBody}',
        s.detailStep,
      ),
    );
    if (moodShift(rows) case (final from, final to)) {
      cards.add(
        WeeklyInsight(
          InsightType.pattern,
          to > from ? s.trendUp : s.trendDown,
          s.trendBody(score.format(from), score.format(to)),
          to > from ? s.repeatJoy : s.lightStep,
        ),
      );
    }
    final parts = <String, int>{};
    for (final e in rows) {
      parts.update(dayPart(s, e.createdAt), (n) => n + 1, ifAbsent: () => 1);
    }
    for (final p in parts.entries) {
      if (rows.length < 3 || p.value * 2 <= rows.length) continue;
      cards.add(
        WeeklyInsight(
          InsightType.pattern,
          s.timeTitle(p.key),
          s.timeBody(s.entryCount(p.value)),
          s.detailStep,
        ),
      );
    }
    final repeated =
        (await topics(rows)).entries.where((t) => t.value > 1).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    for (final t in repeated.take(2)) {
      cards.add(
        WeeklyInsight(
          InsightType.idea,
          s.topicTitle(t.key),
          s.topicBody(s.entryCount(t.value)),
          s.topicStep,
        ),
      );
    }
    return cards;
  }

  @override
  Future<String> weekSummary(List<Entry> week) async {
    final cards = await weeklyInsights(week);
    if (cards.isEmpty) return '';
    final first = cards.first;
    if (first.action.isEmpty) return first.body;
    return '${cards.firstWhere((c) => c.type == InsightType.win).headline} ${first.body}';
  }
}
