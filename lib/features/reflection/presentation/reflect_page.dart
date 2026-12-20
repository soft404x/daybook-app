import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../data/model_manager.dart';
import '../data/reflection_service.dart';

class ReflectPage extends StatefulWidget {
  const ReflectPage({super.key});
  @override
  State<ReflectPage> createState() => _ReflectPageState();
}

class _ReflectPageState extends State<ReflectPage> {
  late final service = context.read<ReflectionService>();
  late Future<List<Reflection>> cards = service.weekly();
  bool busy = false;
  void reload() => setState(() {
    cards = service.weekly();
  });
  Future<void> decide(Reflection card, bool accept) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await service.store.decide(card, accept);
      if (mounted) {
        if (accept) context.message(context.strings.planned);
        reload();
      }
    } catch (_) {
      if (mounted) context.message(context.strings.writeError);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: FutureBuilder(
      future: cards,
      builder: (context, snapshot) {
        final s = context.strings;
        if (snapshot.hasError) return LoadProblem(reload);
        final list = snapshot.data;
        if (list == null) return const NoteSkeleton();
        final index = list.indexWhere((r) => r.status == InsightStatus.pending);
        if (index < 0) {
          final disabled = !service.enabled;
          return ListView(
            padding: const EdgeInsets.all(T.edge),
            children: [
              Text(s.reflect, style: context.type.headlineMedium),
              const SizedBox(height: T.lg),
              StickyNote(
                color: NoteColor.yellow,
                inset: T.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.weekly,
                      style: context.paper(context.type.titleLarge),
                    ),
                    const SizedBox(height: T.md),
                    Text(
                      disabled
                          ? s.weeklyOff
                          : list.isEmpty
                          ? s.noActivity
                          : s.allReviewed,
                      style: context.paper(context.type.bodyLarge),
                    ),
                    const SizedBox(height: T.edge),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: T.black,
                        foregroundColor: T.white,
                      ),
                      onPressed: () {
                        if (disabled) {
                          context.go('/settings');
                        } else if (list.isEmpty) {
                          context.push('/write').then((_) {
                            if (mounted) reload();
                          });
                        } else {
                          context.go('/journal');
                        }
                      },
                      child: Text(
                        disabled
                            ? s.settings
                            : list.isEmpty
                            ? s.newEntry
                            : s.openJournal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        final item = list[index];
        final source = service.prefs.state['generatedBy'] == item.isoWeek
            ? ModelManager.name
            : s.rules;
        return CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  _Progress(index, list.length),
                  const Spacer(),
                  _Card(item),
                  const Spacer(),
                  Wrap(
                    spacing: T.lg,
                    runSpacing: T.md,
                    alignment: WrapAlignment.center,
                    children: [
                      _Decision(
                        'refSkip',
                        s.skipCard,
                        busy ? null : () => decide(item, false),
                      ),
                      if (item.action.isNotEmpty)
                        _Decision(
                          'refAccept',
                          s.planAdd,
                          busy ? null : () => decide(item, true),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      T.edge,
                      T.edge,
                      T.edge,
                      T.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DaybookIcon('refCpu', color: context.tokens.muted),
                        const SizedBox(width: T.xs),
                        Flexible(
                          child: Text(
                            s.generated(source),
                            style: context.type.bodySmall!.copyWith(
                              color: context.tokens.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.index, this.total);
  final int index, total;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.only(top: T.sm),
      child: Column(
        children: [
          Row(
            children: [
              JournalAction(
                'refClose',
                s.openJournal,
                () => context.go('/journal'),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      s.weekly,
                      style: context.type.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    Text('${index + 1}/$total', style: context.type.bodySmall),
                  ],
                ),
              ),
              JournalAction(
                'refMore',
                s.settings,
                () => context.go('/settings'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: T.card,
              vertical: T.gap,
            ),
            child: Row(
              spacing: T.xs,
              children: [
                for (int i = 0; i < total; i++)
                  Expanded(
                    child: Container(
                      height: T.xs,
                      decoration: BoxDecoration(
                        color: i <= index
                            ? context.tokens.ink
                            : context.tokens.line,
                        borderRadius: BorderRadius.circular(T.pill),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.card);
  final Reflection card;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final (label, color) = switch (card.type) {
      InsightType.pattern => (s.patternLabel, NoteColor.pink),
      InsightType.win => (s.winLabel, NoteColor.yellow),
      InsightType.idea => (s.ideaLabel, NoteColor.mint),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: T.xl, vertical: T.lg),
      child: StackedNote(
        color: color,
        inset: T.card,
        foldSize: T.ring,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                decoration: BoxDecoration(
                  color: T.chip,
                  borderRadius: BorderRadius.circular(T.pill),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: T.md,
                  vertical: T.xs,
                ),
                child: Wrap(
                  spacing: T.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const DaybookIcon('refType', color: T.black),
                    Text(label, style: context.paper(context.type.labelMedium)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: T.edge),
            Text(
              card.headline,
              style: context.paper(context.type.headlineSmall),
            ),
            const SizedBox(height: T.sm),
            Text(card.body, style: context.paper(context.type.bodyMedium)),
            if (card.action.isNotEmpty) ...[
              Divider(height: T.xl, color: T.black.withValues(alpha: 0.14)),
              Text(
                s.tryNext.toUpperCase(),
                style: context.paper(context.type.labelMedium),
              ),
              const SizedBox(height: T.xs),
              Text(card.action, style: context.paper(context.type.titleMedium)),
            ],
            const SizedBox(height: T.card),
          ],
        ),
      ),
    );
  }
}

class _Decision extends StatelessWidget {
  const _Decision(this.icon, this.label, this.action);
  final String icon, label;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: action != null,
    child: InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(T.card),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: T.bottomSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: T.xl,
              backgroundColor: context.tokens.surface,
              child: DaybookIcon(icon),
            ),
            const SizedBox(height: T.sm),
            Text(
              label,
              style: context.type.bodySmall!.copyWith(
                color: context.tokens.muted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
