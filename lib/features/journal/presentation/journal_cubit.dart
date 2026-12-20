import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/db/database.dart';
import '../../../core/utils/iso_week.dart';
import '../../insights/domain/statistics.dart';
import '../../reflection/data/reflection_repository.dart';
import '../data/journal_repository.dart';

class JournalState {
  const JournalState({
    this.entries = const [],
    this.today,
    this.streak = 0,
    this.failed = false,
    this.moods = false,
    this.plan = const [],
    this.todayPlan = const [],
    this.weekly,
  });
  final List<Entry> entries;
  final DateTime? today;
  final int streak;
  final bool failed, moods;
  final List<PlanItem> plan, todayPlan;
  final String? weekly;
}

class JournalCubit extends Cubit<JournalState> {
  JournalCubit(this.journal, this.reflections) : super(const JournalState()) {
    reload();
  }
  final JournalRepository journal;
  final ReflectionRepository reflections;
  final _streams = <StreamSubscription<dynamic>>[];
  Timer? _midnight;
  List<Entry>? _items;
  List<PlanItem> _plan = [], _todayPlan = [];
  String? _weekly;
  bool _moods = false;
  void filter(bool moods) {
    _moods = moods;
    _show();
  }

  void _show() {
    final entries = _items;
    if (entries == null || isClosed) return;
    final now = DateTime.now();
    final streak = const CurrentStreak()(
      entries.map(
        (e) => (createdAt: e.createdAt, mood: e.mood, draft: e.draft),
      ),
      now: now,
    );
    emit(
      JournalState(
        today: now,
        streak: streak,
        moods: _moods,
        entries: _moods
            ? entries.where((e) => e.mood != null).toList()
            : entries,
        plan: _plan,
        todayPlan: _todayPlan,
        weekly: _weekly,
      ),
    );
  }

  void _stop() {
    _midnight?.cancel();
    for (final stream in _streams) {
      unawaited(stream.cancel());
    }
    _streams.clear();
  }

  void reload() {
    _stop();
    _items = null;
    _plan = [];
    _todayPlan = [];
    _weekly = null;
    emit(const JournalState());
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), reload);
    void error(Object _) {
      _stop();
      if (!isClosed) emit(const JournalState(failed: true));
    }

    _streams.add(
      journal.timeline().listen((items) {
        _items = items;
        _show();
      }, onError: error),
    );
    _streams.add(
      reflections.plan(now).listen((items) {
        _todayPlan = items;
        _show();
      }, onError: error),
    );
    _streams.add(
      reflections.plan(tomorrow).listen((items) {
        _plan = items;
        _show();
      }, onError: error),
    );
    _streams.add(
      reflections.week(isoWeek(now)).listen((items) {
        _weekly = items
            .where(
              (i) => i.status == InsightStatus.pending && i.action.isNotEmpty,
            )
            .firstOrNull
            ?.headline;
        _show();
      }, onError: error),
    );
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
