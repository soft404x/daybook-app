import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../journal/data/journal_repository.dart';
import '../domain/insights.dart';
import '../domain/statistics.dart';

class InsightsState {
  const InsightsState({this.data, this.failed = false});
  final Insights? data;
  final bool failed;
}

class InsightsCubit extends Cubit<InsightsState> {
  InsightsCubit(this.journal, this.calculate) : super(const InsightsState()) {
    reload();
  }
  final JournalRepository journal;
  final BuildInsights calculate;
  Period _period = Period.week;
  List<Activity>? _history;
  StreamSubscription<List<Activity>>? _subscription;
  Timer? _midnight;
  void reload() {
    unawaited(_subscription?.cancel());
    _midnight?.cancel();
    _history = null;
    emit(const InsightsState());
    _subscription = journal.activity().listen(
      (history) {
        _history = history;
        _refresh();
      },
      onError: (Object _) {
        _midnight?.cancel();
        emit(const InsightsState(failed: true));
      },
    );
  }

  void select(Period period) {
    _period = period;
    _refresh();
  }

  void _refresh() {
    final now = DateTime.now();
    final history = _history;
    if (history == null || isClosed) return;
    emit(InsightsState(data: calculate(history, _period, now)));
    _midnight?.cancel();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      _refresh,
    );
  }

  @override
  Future<void> close() async {
    _midnight?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
