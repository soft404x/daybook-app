import 'package:flutter/foundation.dart';

import '../../../core/db/database.dart';
import '../../../core/utils/iso_week.dart';
import '../../journal/data/journal_repository.dart';
import '../../settings/data/preferences.dart';
import '../domain/router.dart';
import 'model_manager.dart';
import 'reflection_repository.dart';

class ReflectionService {
  ReflectionService(this.journal, this.store, this.engine, this.model);
  final JournalRepository journal;
  final ReflectionRepository store;
  final ReflectionEngineRouter engine;
  final ModelManager model;
  PreferencesCubit get prefs => model.prefs;
  bool get enabled => prefs.state['weekly'] != false;
  Future<List<Entry>> _week(DateTime now) {
    final start = DateTime(now.year, now.month, now.day + 1 - now.weekday);
    return journal.period(
      start,
      DateTime(start.year, start.month, start.day + 7),
    );
  }

  Future<List<Reflection>>? _pending;
  Future<List<Reflection>> weekly() => _pending ??= _load().whenComplete(() {
    _pending = null;
  });
  Future<List<Reflection>> _load() async {
    if (!enabled) return [];
    final now = DateTime.now();
    final id = isoWeek(now);
    final current = await store.loadWeek(id);
    if (current.isNotEmpty) return current;
    final rows = await _week(now);
    if (rows.isEmpty) return [];
    final cards = await engine.weeklyInsights(rows);
    if (!enabled) return [];
    final modelUsed = engine.weeklyUsedModel;
    await store.db.transaction(() async {
      final fresh = await _week(now);
      if (!listEquals(rows.map(_input).toList(), fresh.map(_input).toList())) {
        throw StateError('Journal changed');
      }
      for (final c in cards) {
        await store.add(
          isoWeek: id,
          type: c.type,
          headline: c.headline,
          body: c.body,
          action: c.action,
        );
      }
    });
    await prefs.update('generatedBy', modelUsed ? id : '');
    return store.loadWeek(id);
  }

  // A parallel entry reflection can change the cache, leaving the input intact.
  (int, String, String, DateTime, Object?) _input(Entry e) =>
      (e.id, e.title, e.body, e.createdAt, e.mood);
  Future<String> summary(DateTime start, DateTime end) async {
    if (!enabled) return '';
    final rows = await journal.period(start, end);
    return engine.weekSummary(rows);
  }
}
