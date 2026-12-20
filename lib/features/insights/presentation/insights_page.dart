import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../../reflection/data/reflection_service.dart';
import '../domain/insights.dart';
import 'insights_cubit.dart';
import 'mood_chart.dart';
import 'writing_heatmap.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<InsightsCubit>();
    final data = cubit.state.data;
    final s = context.strings;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(T.edge),
        children: [
          Text(s.insights, style: context.type.headlineMedium),
          const SizedBox(height: T.sm),
          if (cubit.state.failed)
            LoadProblem(cubit.reload)
          else if (data == null)
            const NoteSkeleton()
          else ...[
            _Periods(data.period, cubit.select),
            const SizedBox(height: T.edge),
            _Stats(data),
            const SizedBox(height: T.edge),
            MoodChart(data),
            const SizedBox(height: T.edge),
            if (data.stats.entries > 0)
              _Summary(data)
            else
              StickyNote(
                color: NoteColor.grey,
                inset: T.note,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.noActivity,
                      style: context.paper(context.type.bodyMedium),
                    ),
                    const SizedBox(height: T.sm),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: T.black,
                        foregroundColor: T.white,
                      ),
                      onPressed: () => context.push('/write'),
                      child: Text(s.newEntry),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: T.edge),
            WritingHeatmap(data.heatmap),
          ],
        ],
      ),
    );
  }
}

class _Periods extends StatelessWidget {
  const _Periods(this.selected, this.select);
  final Period selected;
  final ValueChanged<Period> select;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.tokens.surface,
        borderRadius: BorderRadius.circular(T.pill),
      ),
      child: Row(
        children: [
          for (final (period, label) in [
            (Period.week, s.week),
            (Period.month, s.month),
            (Period.year, s.year),
          ])
            Expanded(
              child: Semantics(
                selected: selected == period,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(T.pill),
                  onTap: () => select(period),
                  child: Container(
                    margin: const EdgeInsets.all(T.xs),
                    padding: const EdgeInsets.all(T.sm),
                    constraints: const BoxConstraints(
                      minHeight: T.target - 2 * T.xs,
                    ),
                    decoration: selected == period
                        ? BoxDecoration(
                            color: context.tokens.background,
                            borderRadius: BorderRadius.circular(T.pill),
                            boxShadow: const [T.shadow],
                          )
                        : null,
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.type.bodyMedium!.copyWith(
                        color: selected == period
                            ? context.tokens.ink
                            : context.tokens.muted,
                        fontWeight: selected == period
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats(this.data);
  final Insights data;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final format = NumberFormat.decimalPattern(s.localeName);
    final stats = data.stats;
    final average = stats.averageMood;
    final notes = [
      StatNote(
        color: NoteColor.yellow,
        value: format.format(stats.streak),
        label: s.streak,
      ),
      StatNote(
        color: NoteColor.purple,
        value: format.format(stats.entries),
        label: s.entries,
      ),
      StatNote(
        color: NoteColor.pink,
        value: average == null
            ? s.unrated
            : NumberFormat('0.0', s.localeName).format(average),
        label: s.average,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            MediaQuery.textScalerOf(context).scale(T.edge) > T.card ||
            box.maxWidth < T.target * 7 ||
            stats.entries >= 10000 ||
            stats.streak >= 10000;
        if (wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: T.sm,
            children: notes,
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: T.gap,
            children: [for (final note in notes) Expanded(child: note)],
          ),
        );
      },
    );
  }
}

class _Summary extends StatefulWidget {
  const _Summary(this.data);
  final Insights data;
  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  Insights get data => widget.data;
  late Future<String> summary = load();
  Future<String> load() =>
      context.read<ReflectionService>().summary(data.start, data.end);
  @override
  void didUpdateWidget(_Summary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (data.period == Period.week && data != oldWidget.data) summary = load();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final title = switch (data.period) {
      Period.week => s.weekNote,
      Period.month => s.monthNote,
      Period.year => s.yearNote,
    };
    final average = data.stats.averageMood;
    final text = [
      s.writtenDays(data.stats.writingDays),
      if (average != null) ...[
        s.ratedEntries(data.rated),
        s.moodAverage(NumberFormat('0.0', s.localeName).format(average)),
      ],
    ].join(' ');
    return StickyNote(
      color: NoteColor.grey,
      inset: T.note,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const DaybookIcon('insightSpark', color: T.black),
              const SizedBox(width: T.xs),
              Expanded(
                child: Text(
                  title,
                  style: context
                      .paper(context.type.bodySmall)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: T.xs),
          if (data.period == Period.week)
            FutureBuilder(
              future: summary,
              builder: (context, snapshot) => Text(
                snapshot.data?.isNotEmpty == true ? snapshot.data! : text,
                style: context.paper(context.type.bodyMedium),
              ),
            )
          else
            Text(text, style: context.paper(context.type.bodyMedium)),
          const SizedBox(height: T.md),
        ],
      ),
    );
  }
}
