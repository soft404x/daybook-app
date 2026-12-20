import 'dart:math' show max;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/entry_grid.dart';
import '../../../shared/widgets/journal_ui.dart';
import 'calendar_cubit.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CalendarCubit>();
    final state = cubit.state;
    final date = state.selected;
    final s = context.strings;
    void write() =>
        context.push('/write?date=${date.toIso8601String().split('T').first}');
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: s.newEntry,
        onPressed: write,
        child: const DaybookIcon('plus', color: T.white),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  T.edge,
                  T.md,
                  T.edge,
                  T.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MonthHeader(date),
                    if (state.failed)
                      LoadProblem(() => cubit.load(date))
                    else if (state.days == null)
                      const NoteSkeleton()
                    else ...[
                      _Month(state),
                      const SizedBox(height: T.md),
                      const _Legend(),
                      const SizedBox(height: T.edge),
                      Text(
                        (s.localeName == 'en'
                                ? DateFormat('EEEE, d MMMM', s.localeName)
                                : DateFormat.MMMMEEEEd(s.localeName))
                            .format(date),
                        style: context.type.titleSmall,
                      ),
                      if (state.entries.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              const SizedBox(height: T.edge),
                              Text(s.emptyDay),
                              TextButton(
                                onPressed: write,
                                child: Text(s.newEntry),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                T.edge,
                T.xs,
                T.edge,
                T.bottomSpace,
              ),
              sliver: EntryGrid(state.entries),
            ),
          ],
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month(this.state);
  final CalendarState state;
  @override
  Widget build(BuildContext context) {
    final date = state.selected;
    final locale = context.strings.localeName;
    final first = DateTime(date.year, date.month);
    final offset = first.weekday % 7;
    final length = DateTime(date.year, date.month + 1, 0).day;
    final labels = DateFormat.E(locale).dateSymbols.NARROWWEEKDAYS;
    final numbers = NumberFormat.decimalPattern(locale);
    final now = DateTime.now();
    return LayoutBuilder(
      builder: (context, box) {
        // Keep a full two-digit date and a 48 dp target at larger text sizes.
        final diameter = max(
          T.dayCircle,
          MediaQuery.textScalerOf(context).scale(T.dayText) * 1.5,
        );
        final grid = Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (final label in labels)
                  Center(
                    child: Text(
                      label,
                      style: context.type.labelMedium!.copyWith(
                        color: context.tokens.muted,
                      ),
                    ),
                  ),
              ],
            ),
            for (var row = 0; row * 7 < offset + length; row++)
              TableRow(
                children: [
                  for (var i = 0; i < 7; i++)
                    Builder(
                      builder: (context) {
                        final day = row * 7 + i - offset + 1;
                        if (day < 1 || day > length) {
                          return const SizedBox.shrink();
                        }
                        final current = DateTime(date.year, date.month, day);
                        return _DayCell(
                          date: current,
                          number: numbers.format(day),
                          today: DateUtils.isSameDay(now, current),
                          selected: date.day == day,
                          hasEntries: state.days!.containsKey(day),
                          mood: state.mood(day),
                          diameter: diameter,
                        );
                      },
                    ),
                ],
              ),
          ],
        );
        final minWidth = 7 * (diameter + T.gap);
        if (box.maxWidth >= minWidth) return grid;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: minWidth, child: grid),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.number,
    required this.today,
    required this.selected,
    required this.hasEntries,
    required this.mood,
    required this.diameter,
  });
  final DateTime date;
  final String number;
  final bool today, selected, hasEntries;
  final Mood? mood;
  final double diameter;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final fill = hasEntries
        ? T.papers[mood?.color ?? NoteColor.grey]!.$1
        : null;
    final label = [
      DateFormat.yMMMMEEEEd(s.localeName).format(date),
      if (today) s.today,
      if (hasEntries) s.entries,
      if (mood != null) context.moodName(mood!),
    ].join(', ');
    void selectDay() => context.read<CalendarCubit>().select(date.day);
    return Semantics(
      onTap: selectDay,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: selectDay,
        customBorder: const CircleBorder(),
        child: Center(
          child: Container(
            width: diameter + T.gap,
            height: diameter + T.gap,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: today || selected
                  ? Border.all(
                      color: today ? context.tokens.ink : context.tokens.muted,
                      width: T.stroke,
                    )
                  : null,
            ),
            child: Container(
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
              child: Text(
                number,
                style: context.type.bodySmall!.copyWith(
                  color: hasEntries
                      ? T.black
                      : date.isAfter(DateTime.now())
                      ? context.tokens.muted
                      : context.tokens.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  decoration: selected && !today
                      ? TextDecoration.underline
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader(this.date);
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalendarCubit>();
    final s = context.strings;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(s.calendar, style: context.type.headlineMedium),
              OutlinedButton(
                onPressed: () => cubit.load(DateTime.now()),
                child: Text(s.today),
              ),
            ],
          ),
        ),
        Row(
          children: [
            JournalAction(
              'previousMonth',
              s.previousMonth,
              () => cubit.step(-1),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(s.localeName).format(date),
                style: context.type.titleMedium,
              ),
            ),
            JournalAction('nextMonth', s.nextMonth, () => cubit.step(1)),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: T.sm,
      spacing: T.sm,
      children: [
        for (final mood in Mood.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: T.smallFace,
                height: T.smallFace,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: T.papers[mood.color]!.$1,
                ),
                child: FittedBox(child: DaybookIcon(mood.name, color: T.black)),
              ),
              const SizedBox(width: T.xs),
              Text(context.moodName(mood), style: context.type.labelMedium),
            ],
          ),
      ],
    ),
  );
}
