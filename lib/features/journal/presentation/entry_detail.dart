import '../../../core/security/locked_notes.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../data/journal_repository.dart';
import '../../collections/data/collection_repository.dart';
import '../../collections/presentation/folder_actions.dart';

class EntryDetail extends StatefulWidget {
  const EntryDetail({
    super.key,
    required this.id,
    required this.folders,
    required this.repository,
  });
  final CollectionRepository folders;
  final int id;
  final JournalRepository repository;
  @override
  State<EntryDetail> createState() => _EntryDetailState();
}

class _EntryDetailState extends State<EntryDetail> {
  late Future<EntryDetails> data = widget.repository.load(widget.id);
  void reload() => setState(() {
    data = widget.repository.load(widget.id);
  });
  void back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/journal');
    }
  }

  Future<void> remove() async {
    final s = context.strings;
    if (!await confirmRemoval(context, s.deleteEntry) || !mounted) return;
    try {
      await widget.repository.delete(widget.id);
      if (mounted) back();
    } catch (_) {
      if (mounted) context.message(s.writeError);
    }
  }

  Future<void> share(String text) async {
    try {
      final box = context.findRenderObject()! as RenderBox;
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) context.message(context.strings.shareError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: data,
          builder: (context, result) {
            final details = result.data;
            final entry = details?.entry;
            final text = [
              entry?.title,
              entry?.body,
            ].nonNulls.where((v) => v.trim().isNotEmpty).join('\n\n');
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    T.xs,
                    T.sm,
                    T.xs,
                    T.xs,
                  ),
                  child: Row(
                    children: [
                      JournalAction(
                        'back',
                        MaterialLocalizations.of(context).backButtonTooltip,
                        back,
                      ),
                      const Spacer(),
                      JournalAction(
                        'share',
                        s.share,
                        text.isEmpty ? null : () => share(text),
                      ),
                      PopupMenuButton<String>(
                        tooltip: s.more,
                        icon: const DaybookIcon('more'),
                        onSelected: (action) async {
                          if (action == 'delete') {
                            await remove();
                          } else if (entry != null) {
                            await moveEntry(context, widget.folders, entry);
                            if (mounted) reload();
                          }
                        },
                        itemBuilder: (_) => [
                          if (entry != null)
                            PopupMenuItem(value: 'move', child: Text(s.move)),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(s.deleteEntry),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (result.hasError)
                  Expanded(child: LoadProblem(reload))
                else if (details == null)
                  const NoteSkeleton()
                else ...[
                  Expanded(child: _DetailBody(details)),
                  _EditActions(
                    widget.id,
                    reload,
                    () => lockItem(
                      context,
                      widget.repository.db,
                      widget.id,
                      done: back,
                    ),
                    back,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody(this.data);
  final EntryDetails data;
  @override
  Widget build(BuildContext context) {
    final e = data.entry;
    final s = context.strings;
    Widget chip(Widget child) => Container(
      padding: const EdgeInsets.symmetric(horizontal: T.md, vertical: T.sm),
      decoration: BoxDecoration(
        color: T.chip,
        borderRadius: BorderRadius.circular(T.pill),
      ),
      child: child,
    );
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: T.edge),
      children: [
        StickyNote(
          color: e.noteColor,
          inset: T.pageInset,
          foldSize: T.ring,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.dateLine(e.createdAt),
                style: context.paper(context.type.bodySmall),
              ),
              const SizedBox(height: T.xs),
              Text(
                e.title.isEmpty ? s.untitled : e.title,
                style: context.paper(context.type.titleLarge),
              ),
              if (e.mood != null) ...[
                const SizedBox(height: T.md),
                chip(PaperMood(e.mood!, detail: true)),
              ],
              const SizedBox(height: T.edge),
              SelectableText(
                e.body,
                style: context.paper(context.type.bodyLarge),
              ),
              if (data.photo != null) ...[
                const SizedBox(height: T.edge),
                EntryImage(data.photo!),
              ],
              const SizedBox(height: T.edge),
              Wrap(
                spacing: T.sm,
                runSpacing: T.sm,
                children: [
                  for (final tag in data.tags)
                    chip(
                      Text(
                        '#$tag',
                        style: context.paper(context.type.bodySmall),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: T.edge),
            ],
          ),
        ),
        if (e.aiReflection?.isNotEmpty == true)
          Container(
            margin: const EdgeInsets.only(top: T.edge),
            padding: const EdgeInsets.all(T.edge),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(T.card),
              border: Border.all(color: context.tokens.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: T.xs,
                  children: [
                    const DaybookIcon('detailSpark'),
                    Text(s.onDevice, style: context.type.titleSmall),
                  ],
                ),
                const SizedBox(height: T.sm),
                Text(e.aiReflection!),
              ],
            ),
          ),
        const SizedBox(height: T.edge),
      ],
    );
  }
}

class _EditActions extends StatelessWidget {
  const _EditActions(this.id, this.reload, this.lock, this.back);
  final int id;
  final VoidCallback reload, lock, back;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.all(T.edge),
      child: Row(
        spacing: T.gap,
        children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(T.row),
                backgroundColor: T.black,
                foregroundColor: T.white,
              ),
              onPressed: () async {
                final locked = await context.push<bool>('/write?id=$id');
                if (context.mounted) {
                  if (locked == true) {
                    back();
                  } else {
                    reload();
                  }
                }
              },
              icon: const DaybookIcon('edit', color: T.white),
              label: Text(s.editEntry),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.tokens.surface,
            ),
            child: JournalAction('detailLock', s.entryLock, lock),
          ),
        ],
      ),
    );
  }
}
