import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/controls.dart';
import '../domain/insights.dart';
import 'insight_panel.dart';

class MoodChart extends StatelessWidget {
  const MoodChart(this.data, {super.key});
  final Insights data;
  String _range(BuildContext context) {
    final s = context.strings;
    final locale = s.localeName;
    final start = data.start;
    final end = DateTime(data.end.year, data.end.month, data.end.day - 1);
    final short = DateFormat.MMMd(locale);
    return switch (data.period) {
      Period.week => s.dateRange(
        short.format(start),
        start.month == end.month
            ? DateFormat.d(locale).format(end)
            : short.format(end),
      ),
      Period.month => DateFormat.yMMMM(locale).format(start),
      Period.year => DateFormat.y(locale).format(start),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final title = switch (data.period) {
      Period.week => s.moodWeek,
      Period.month => s.moodMonth,
      Period.year => s.moodYear,
    };
    final dates = data.chart.keys.toList();
    final points = [
      for (final (i, value) in data.chart.values.indexed)
        if (value != null) FlSpot(i.toDouble(), value),
    ];
    final dateFormat = data.period == Period.year
        ? DateFormat.MMMM(s.localeName)
        : DateFormat.MMMd(s.localeName);
    final number = NumberFormat('0.0', s.localeName);
    String describe(FlSpot spot) => s.moodPoint(
      dateFormat.format(dates[spot.x.toInt()]),
      context.moodName(Insights.nearest(spot.y)),
      number.format(spot.y),
    );
    return InsightPanel(
      title: title,
      subtitle: _range(context),
      child: points.isEmpty
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: T.plotHeight),
              child: Center(
                child: Text(
                  data.stats.entries == 0 ? s.noMood : s.addMood,
                  textAlign: TextAlign.center,
                  style: context.type.bodySmall!.copyWith(
                    color: context.tokens.muted,
                  ),
                ),
              ),
            )
          : _Plot(
              key: ObjectKey(data),
              points: points,
              dates: dates,
              period: data.period,
              describe: describe,
            ),
    );
  }
}

class _Plot extends StatefulWidget {
  const _Plot({
    required super.key,
    required this.points,
    required this.dates,
    required this.period,
    required this.describe,
  });
  final List<FlSpot> points;
  final List<DateTime> dates;
  final Period period;
  final String Function(FlSpot) describe;
  @override
  State<_Plot> createState() => _PlotState();
}

class _PlotState extends State<_Plot> {
  FlSpot? selected;
  @override
  Widget build(BuildContext context) {
    final spot = selected;
    return Column(
      children: [
        Semantics(
          label: widget.points.map(widget.describe).join('\n'),
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: T.chartMargin),
            child: SizedBox(height: T.plotHeight, child: _plot(context)),
          ),
        ),
        _Axis(widget.dates, widget.period),
        if (spot != null)
          Padding(
            padding: const EdgeInsets.only(top: T.sm),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: T.sm,
              children: [
                DaybookIcon(Insights.nearest(spot.y).name),
                Text(widget.describe(spot), style: context.type.bodySmall),
              ],
            ),
          ),
      ],
    );
  }

  Widget _plot(BuildContext context) {
    final length = widget.dates.length;
    final points = widget.points;
    final t = context.tokens;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: length - 1.0,
        minY: 0.5,
        maxY: 5.5,
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.line, strokeWidth: T.stroke / 2),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: false,
          touchSpotThreshold: T.target / 2,
          touchCallback: (event, response) {
            if (event is FlTapUpEvent ||
                event is FlLongPressStart ||
                event is FlLongPressMoveUpdate) {
              final point = response?.lineBarSpots?.firstOrNull;
              if (mounted) {
                setState(() {
                  selected = point;
                });
              }
            }
          },
        ),
        lineBarsData: [
          LineChartBarData(
            spots: points,
            color: t.ink,
            barWidth: T.stroke,
            dotData: FlDotData(
              getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                radius: length > 12 ? T.xs : T.pointRadius,
                strokeWidth: T.pointBorder,
                strokeColor: t.ink,
                color: T.papers[Insights.nearest(spot.y).color]!.$1,
              ),
            ),
          ),
        ],
      ),
      duration: Duration.zero,
    );
  }
}

class _Axis extends StatelessWidget {
  const _Axis(this.dates, this.period);
  final List<DateTime> dates;
  final Period period;
  @override
  Widget build(BuildContext context) {
    final locale = context.strings.localeName;
    final symbols = DateFormat.E(locale).dateSymbols;
    String label(DateTime date) => switch (period) {
      Period.week => symbols.NARROWWEEKDAYS[date.weekday % 7],
      Period.month => DateFormat.d(locale).format(date),
      Period.year => symbols.NARROWMONTHS[date.month - 1],
    };
    final large = MediaQuery.textScalerOf(context).scale(T.md) > T.edge;
    final step = switch (period) {
      Period.week => large ? 2 : 1,
      Period.month => large ? 10 : 7,
      Period.year => large ? 3 : 1,
    };
    return LayoutBuilder(
      builder: (context, box) {
        final width = large ? T.target : T.plotLabel;
        return SizedBox(
          height: MediaQuery.textScalerOf(context).scale(T.edge),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < dates.length; i += step)
                Positioned(
                  left:
                      T.chartMargin +
                      (box.maxWidth - 2 * T.chartMargin) *
                          i /
                          (dates.length - 1) -
                      width / 2,
                  width: width,
                  child: Text(
                    label(dates[i]),
                    textAlign: TextAlign.center,
                    style: context.type.labelMedium!.copyWith(
                      color: context.tokens.muted,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
