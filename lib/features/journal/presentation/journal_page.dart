import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/entry_card.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../../reflection/data/reflection_service.dart';
import 'journal_cubit.dart';

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<JournalCubit, JournalState>(
    builder: (context, state) {
      final s = context.strings;
      final today = state.today;
      final cards = <Widget>[
        if (!state.moods) _Prompt(),
        if (!state.moods &&
            state.weekly != null &&
            context.read<ReflectionService>().enabled)
          InkWell(
            onTap: () => context.go("/reflect"),
            child: _Weekly(state.weekly!),
          ),
        if (!state.moods && state.todayPlan.isNotEmpty)
          _Plan(state.todayPlan, s.today),
        if (!state.moods && state.plan.isNotEmpty)
          _Plan(state.plan, s.tomorrow),
      ];
      return SafeArea(
        child: state.failed
            ? LoadProblem(context.read<JournalCubit>().reload)
            : today == null
            ? const NoteSkeleton()
            : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(T.edge),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          _Header(today, state.streak),
                          const SizedBox(height: T.edge),
                          _Tiles(state.moods),
                        ],
                      ),
                    ),
                  ),
                  if (state.moods && state.entries.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(T.edge),
                        child: Column(
                          children: [
                            Text(s.noMood, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: () => context.push('/write'),
                              child: Text(s.newEntry),
                            ),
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
                    sliver: SliverMasonryGrid.count(
                      crossAxisCount:
                          MediaQuery.textScalerOf(context).scale(T.edge) > T.lg
                          ? 1
                          : 2,
                      mainAxisSpacing: T.md,
                      crossAxisSpacing: T.md,
                      childCount: cards.length + state.entries.length,
                      itemBuilder: (context, i) => i < cards.length
                          ? cards[i]
                          : EntryCard(state.entries[i - cards.length], today),
                    ),
                  ),
                  if (kDebugMode)
                    SliverToBoxAdapter(
                      child: TextButton(
                        onPressed: () => context.push('/widgetbook'),
                        child: Text(s.gallery),
                      ),
                    ),
                ],
              ),
      );
    },
  );
}

class _Header extends StatelessWidget {
  const _Header(this.today, this.streak);
  final DateTime today;
  final int streak;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.journal, style: context.type.headlineMedium),
        Text(
          DateFormat(
            s.localeName == 'en'
                ? 'EEEE, d MMMM'
                : DateFormat.MMMMEEEEd(s.localeName).pattern,
            s.localeName,
          ).format(today),
          style: context.type.bodySmall!.copyWith(color: context.tokens.muted),
        ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        JournalAction(
          'search',
          s.search,
          () => context.push('/collections?search=true'),
        ),
        Semantics(
          label: s.streakLabel(streak),
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: T.md,
              vertical: T.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(T.pill),
              color: T.papers[NoteColor.yellow]!.$1,
            ),
            child: Row(
              children: [
                const DaybookIcon('flame', color: T.black),
                const SizedBox(width: T.xs),
                Text(
                  NumberFormat.decimalPattern(s.localeName).format(streak),
                  style: context.paper(context.type.titleSmall),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (MediaQuery.textScalerOf(context).scale(T.edge) > T.lg) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: T.sm),
          Align(alignment: AlignmentDirectional.centerEnd, child: actions),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: heading),
        actions,
      ],
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles(this.moods);
  final bool moods;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final select = context.read<JournalCubit>().filter;
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            MediaQuery.textScalerOf(context).scale(T.tile) * 4 > box.maxWidth
            ? 2
            : 4;
        final width = (box.maxWidth - T.gap * (columns - 1)) / columns;
        return Wrap(
          spacing: T.gap,
          runSpacing: T.sm,
          children: [
            for (final (icon, label, active, action)
                in <(String, String, bool, VoidCallback?)>[
                  ('notes', s.notes, !moods, () => select(false)),
                  (
                    'voice',
                    s.voice,
                    false,
                    () => context.push('/write?voice=true'),
                  ),
                  ('moods', s.moods, moods, () => select(true)),
                  (
                    'folders',
                    s.folders,
                    false,
                    () => context.push('/collections'),
                  ),
                ])
              SizedBox(
                width: width,
                child: Semantics(
                  selected: active,
                  button: true,
                  enabled: action != null,
                  child: InkWell(
                    onTap: action,
                    child: Column(
                      children: [
                        Container(
                          height: T.row,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active
                                ? context.tokens.background
                                : context.tokens.surface,
                            borderRadius: BorderRadius.circular(T.edge),
                            border: active
                                ? Border.all(
                                    color: context.tokens.ink,
                                    width: T.stroke,
                                  )
                                : null,
                          ),
                          child: DaybookIcon(
                            icon,
                            color: active
                                ? context.tokens.ink
                                : context.tokens.muted,
                          ),
                        ),
                        const SizedBox(height: T.xs),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.type.labelMedium!.copyWith(
                            color: active
                                ? context.tokens.ink
                                : context.tokens.muted,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Prompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push('/write?prompt=true'),
        child: StackedNote(
          color: NoteColor.grey,
          child: Padding(
            padding: const EdgeInsets.all(T.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.prompt, style: context.paper(context.type.labelMedium)),
                const SizedBox(height: T.xs),
                Text(
                  s.question,
                  style: context.paper(context.type.titleMedium),
                ),
                const SizedBox(height: T.sm),
                Text(s.write, style: context.paper(context.type.bodySmall)),
                const SizedBox(height: T.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan(this.items, this.label);
  final String label;
  final List<PlanItem> items;
  @override
  Widget build(BuildContext context) => StickyNote(
    color: NoteColor.purple,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.paper(context.type.titleSmall)),
        for (final item in items)
          Row(
            children: [
              Checkbox(
                value: item.done,
                onChanged: (v) async {
                  try {
                    await context.read<JournalCubit>().reflections.check(
                      item.id,
                      v == true,
                    );
                  } catch (_) {
                    if (context.mounted) {
                      context.message(context.strings.writeError);
                    }
                  }
                },
                semanticLabel: item.description,
              ),
              Expanded(
                child: Text(
                  item.description,
                  style: context.paper(context.type.bodySmall),
                ),
              ),
            ],
          ),
        Wrap(
          spacing: T.xs,
          children: [
            const DaybookIcon('planSpark', color: T.black),
            Text(
              context.strings.fromReflection,
              style: context.paper(context.type.labelMedium),
            ),
          ],
        ),
        const SizedBox(height: T.edge),
      ],
    ),
  );
}

class _Weekly extends StatelessWidget {
  const _Weekly(this.headline);
  final String headline;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return StickyNote(
      color: NoteColor.grey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: T.xs,
            children: [
              const DaybookIcon('weeklySpark', color: T.black),
              Text(s.weekly, style: context.paper(context.type.labelMedium)),
            ],
          ),
          const SizedBox(height: T.sm),
          Text(s.ready, style: context.paper(context.type.titleSmall)),
          const SizedBox(height: T.xs),
          Text(headline, style: context.paper(context.type.bodySmall)),
          const SizedBox(height: T.edge),
        ],
      ),
    );
  }
}
