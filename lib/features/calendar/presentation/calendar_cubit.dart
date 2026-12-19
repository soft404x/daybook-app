import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../journal/data/journal_repository.dart';

class CalendarState {
  const CalendarState(this.selected, {this.days, this.failed = false});
  final DateTime selected;
  final Map<int, List<Entry>>? days;
  final bool failed;
  List<Entry> get entries => days?[selected.day] ?? const [];
  Mood? mood(int day) =>
      days?[day]?.map((entry) => entry.mood).nonNulls.firstOrNull;
}

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit(this.repository, {DateTime? initial})
    : super(CalendarState(initial ?? DateTime.now())) {
    load(state.selected);
  }
  final JournalRepository repository;
  StreamSubscription<List<Entry>>? _watch;
  void select(int day) => emit(
    CalendarState(
      DateTime(state.selected.year, state.selected.month, day),
      days: state.days,
    ),
  );
  void step(int delta) {
    final date = state.selected;
    final last = DateTime(date.year, date.month + delta + 1, 0).day;
    load(DateTime(date.year, date.month + delta, date.day.clamp(1, last)));
  }

  void load(DateTime date) {
    unawaited(_watch?.cancel());
    emit(CalendarState(date));
    _watch = repository
        .watch(
          start: DateTime(date.year, date.month),
          end: DateTime(date.year, date.month + 1),
        )
        .listen(
          (items) {
            final days = <int, List<Entry>>{};
            for (final e in items) {
              (days[e.createdAt.toLocal().day] ??= []).add(e);
            }
            emit(CalendarState(state.selected, days: days));
          },
          onError: (Object _) =>
              emit(CalendarState(state.selected, failed: true)),
        );
  }

  @override
  Future<void> close() async {
    await _watch?.cancel();
    return super.close();
  }
}
