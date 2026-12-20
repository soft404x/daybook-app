import 'package:intl/intl.dart';

import '../../../app/l10n/strings.dart';
import '../../../app/l10n/strings_en.dart';
import '../../../app/l10n/strings_km.dart';
import '../../../core/db/database.dart';
import 'reflection_engine.dart';

Strings language(Iterable<Entry> entries) =>
    entries.any((e) => khmer(content(e))) ? StringsKm() : StringsEn();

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
    final days = <int, List<int>>{};
    for (final e in rows) {
      if (e.mood != null) {
        (days[e.createdAt.toLocal().weekday] ??= []).add(e.mood!.score);
      }
    }
    double mean(Iterable<int> values) =>
        values.reduce((a, b) => a + b) / values.length;
    final ranked = days.keys.toList()
      ..sort((a, b) => mean(days[b]!).compareTo(mean(days[a]!)));
    final count = s.weekCount(s.entryCount(rows.length));
    final avg = days.isEmpty
        ? null
        : NumberFormat(
            '0.0',
            s.localeName,
          ).format(mean(days.values.expand((v) => v)));
    if (ranked.length > 1 &&
        mean(days[ranked.first]!) != mean(days[ranked.last]!)) {
      final format = DateFormat.EEEE(s.localeName);
      String name(int index) => format.format(DateTime(2024, 1, index));
      final best = name(ranked.first);
      cards.add(
        WeeklyInsight(
          InsightType.pattern,
          s.bestDay(best),
          s.moodRange(best, avg!, name(ranked.last)),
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
