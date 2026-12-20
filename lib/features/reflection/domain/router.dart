import '../../../core/db/database.dart';
import 'reflection_engine.dart';
import 'rules.dart';

class ReflectionEngineRouter implements ReflectionEngine {
  ReflectionEngineRouter(this.rules, this.local);
  final RuleBasedEngine rules;
  final ReflectionEngine local;
  bool weeklyUsedModel = false;
  @override
  Future<bool> get isReady async => true;
  Future<T> _route<T>(
    List<Entry> rows,
    Future<T> Function(ReflectionEngine) compute, {
    bool weekly = false,
  }) async {
    if (weekly) weeklyUsedModel = false;
    if (rows.isNotEmpty && !rows.any((e) => danger(content(e)))) {
      try {
        if (await local.isReady) {
          final value = await compute(local);
          if (weekly) weeklyUsedModel = true;
          return value;
        }
      } catch (_) {
        /* A missing, invalid or slow local model uses the offline templates. */
      }
    }
    return compute(rules);
  }

  @override
  Future<EntryReflection> reflectOnEntry(Entry entry) {
    if (entry.isLocked) throw StateError('Locked');
    return _route([entry], (e) => e.reflectOnEntry(entry));
  }

  List<Entry> _eligible(List<Entry> rows) =>
      rows.where((e) => !e.isLocked && !e.draft).toList();
  @override
  Future<List<WeeklyInsight>> weeklyInsights(List<Entry> week) {
    final rows = _eligible(week);
    return _route(rows, (e) => e.weeklyInsights(rows), weekly: true);
  }

  @override
  Future<String> weekSummary(List<Entry> week) {
    final rows = _eligible(week);
    return _route(rows, (e) => e.weekSummary(rows));
  }
}
