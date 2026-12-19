import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/widgets/journal_ui.dart';
import 'insight_panel.dart';

class WritingHeatmap extends StatelessWidget {
  const WritingHeatmap(this.days, {super.key});
  final Map<DateTime, int> days;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final dates = days.keys.toList();
    final format = DateFormat.MMMEd(s.localeName);
    String describe(DateTime date) =>
        s.dayCount(format.format(date), s.entryCount(days[date]!));
    final recorded = dates
        .where((date) => days[date]! > 0)
        .toList()
        .reversed
        .toList();
    return InsightPanel(
      title: s.heatTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final side = ((box.maxWidth - T.cellGap * 11) / 12).clamp(
                0.0,
                T.card,
              );
              return Semantics(
                button: recorded.isNotEmpty,
                label: s.heatTitle,
                child: InkWell(
                  onTap: recorded.isEmpty
                      ? null
                      : () => showModalBottomSheet<void>(
                          context: context,
                          useSafeArea: true,
                          builder: (context) => SafeArea(
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: recorded.length,
                              itemBuilder: (_, index) {
                                final date = recorded[index];
                                return ListTile(
                                  leading: _Cell(days[date]!, T.card),
                                  title: Text(describe(date)),
                                );
                              },
                            ),
                          ),
                        ),
                  child: Row(
                    spacing: T.cellGap,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var week = 0; week < 12; week++)
                        Column(
                          spacing: T.cellGap,
                          children: [
                            for (var day = 0; day < 7; day++)
                              _Cell(days[dates[week * 7 + day]]!, side),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: T.md),
          Wrap(
            spacing: T.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(s.heatLess, style: context.type.labelMedium),
              for (var i = 0; i < T.heat.length; i++) _Cell(i, T.md),
              Text(s.heatMore, style: context.type.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.count, this.side);
  final int count;
  final double side;
  @override
  Widget build(BuildContext context) => Container(
    width: side,
    height: side,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(T.cellRadius),
      color: count == 0 && Theme.of(context).brightness == Brightness.dark
          ? context.tokens.surface
          : T.heat[count.clamp(0, T.heat.length - 1)],
    ),
  );
}
