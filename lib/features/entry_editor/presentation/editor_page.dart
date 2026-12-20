import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/security/locked_notes.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../../shared/widgets/notes.dart';
import '../../journal/data/journal_repository.dart';
import '../../reflection/data/reflection_service.dart';
import '../../reflection/presentation/entry_reflection.dart';
import 'dictation.dart';
import 'editor_cubit.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({
    super.key,
    required this.repository,
    this.id,
    this.selectedDate,
    this.folderId,
    this.prompt = false,
    this.voice = false,
  });
  final JournalRepository repository;
  final int? id, folderId;
  final DateTime? selectedDate;
  final bool prompt, voice;
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late Future<EntryDetails?> initial = load();
  Future<EntryDetails?> load() async => widget.id == null
      ? null
      : await widget.repository.load(widget.id!, resume: true);
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: initial,
    builder: (context, result) {
      if (result.hasError) {
        return Scaffold(
          appBar: AppBar(),
          body: LoadProblem(
            () => setState(() {
              initial = load();
            }),
          ),
        );
      }
      if (result.connectionState != ConnectionState.done) {
        return const Scaffold(body: NoteSkeleton());
      }
      return BlocProvider(
        create: (_) => EditorCubit(
          widget.repository,
          result.data,
          selectedDate: widget.selectedDate,
          folderId: widget.folderId,
        ),
        child: _Editor(widget.prompt, widget.voice),
      );
    },
  );
}

class _Editor extends StatefulWidget {
  const _Editor(this.prompt, this.voice);
  final bool prompt, voice;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> with WidgetsBindingObserver {
  late final EditorCubit editor;
  @override
  void initState() {
    super.initState();
    editor = context.read<EditorCubit>();
    WidgetsBinding.instance.addObserver(this);
    if (widget.voice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) dictate();
      });
    }
  }

  Future<void> dictate() async {
    FocusScope.of(context).unfocus();
    final words = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const Dictation(),
    );
    if (mounted && words != null) editor.appendVoice(words);
  }

  Future<void> reflect() async {
    final service = context.read<ReflectionService>();
    final snapshot = editor.snapshot;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RepositoryProvider.value(
        value: service,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(T.edge),
            child: ReflectionCard(snapshot, onResult: editor.remember),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(editor.flush());
    }
  }

  Future<void> addTag() async {
    final s = context.strings;
    var name = '';
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.addTag),
        scrollable: true,
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(hintText: s.tagName),
          onChanged: (v) => name = v,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, name),
            child: Text(s.add),
          ),
        ],
      ),
    );
    if (value != null && mounted) editor.addTag(value);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.watch<EditorCubit>();
    return BlocListener<EditorCubit, ({SaveState status, int revision})>(
      listener: (context, state) {
        if (state.status == SaveState.done) {
          if (context.canPop()) {
            context.pop(c.locked);
          } else {
            context.go('/journal');
          }
        }
        if (state.status == SaveState.photoError) context.message(s.photoError);
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(c.finish());
        },
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _EditorHeader(c),
                Expanded(child: _EditorFields(c, widget.prompt, addTag)),
                if (c.state.status == SaveState.failed)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.writeError),
                      TextButton(onPressed: c.flush, child: Text(s.retry)),
                    ],
                  ),
                if (MediaQuery.viewInsetsOf(context).bottom == 0)
                  _Toolbar(c, addTag, dictate, reflect),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorHeader extends StatelessWidget {
  const _EditorHeader(this.c);
  final EditorCubit c;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(T.xs, T.gap, T.edge, T.xs),
      child: Row(
        children: [
          JournalAction(
            'close',
            MaterialLocalizations.of(context).closeButtonTooltip,
            c.busy ? null : () => c.finish(),
          ),
          Expanded(
            child: Text(
              c.originalId == null ? s.newEntry : s.editEntry,
              textAlign: TextAlign.center,
              style: context.type.titleMedium,
            ),
          ),
          FilledButton(
            onPressed: c.canSave && !c.busy
                ? () => c.finish(publish: true)
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: context.tokens.ink,
              foregroundColor: context.tokens.background,
            ),
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}

class _WritingPaper extends StatelessWidget {
  const _WritingPaper(this.c, this.prompt);
  final EditorCubit c;
  final bool prompt;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    InputDecoration decoration(String hint) => InputDecoration(
      isCollapsed: true,
      border: InputBorder.none,
      hintText: hint,
      hintStyle: context.paper(context.type.bodyLarge),
    );
    return StickyNote(
      color: c.color,
      inset: T.pageInset,
      foldSize: T.pageFold,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: T.editorHeight - T.pageInset * 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              initialValue: c.title,
              readOnly: c.busy,
              style: context.paper(context.type.headlineSmall),
              cursorColor: T.black,
              decoration: decoration(s.titleHint).copyWith(
                constraints: const BoxConstraints(minHeight: T.target),
              ),
              textInputAction: TextInputAction.next,
              onChanged: (v) => c.change(title: v),
              maxLines: null,
            ),
            const SizedBox(height: T.sm),
            TextFormField(
              key: ValueKey(c.voiceRevision),
              initialValue: c.body,
              readOnly: c.busy,
              style: context.paper(context.type.bodyLarge),
              cursorColor: T.black,
              decoration: decoration(prompt ? s.question : s.bodyHint),
              minLines: 5,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              onChanged: (v) => c.change(body: v),
            ),
            if (c.photo != null) ...[
              EntryImage(c.photo!),
              TextButton(
                onPressed: c.busy ? null : c.removePhoto,
                child: Text(
                  s.removePhoto,
                  style: context.paper(context.type.bodySmall),
                ),
              ),
            ],
            const SizedBox(height: T.md),
            Text(
              s.words(c.wordCount),
              style: context.paper(context.type.labelMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar(this.c, this.addTag, this.dictate, this.reflect);
  final VoidCallback dictate, reflect;
  final EditorCubit c;
  final VoidCallback addTag;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(T.edge, T.sm, T.edge, T.lg),
      padding: const EdgeInsets.all(T.xs),
      decoration: BoxDecoration(
        color: context.tokens.surface,
        borderRadius: BorderRadius.circular(T.xl),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          JournalAction('mic', s.voice, c.busy ? null : dictate),
          JournalAction('photo', s.photo, c.busy ? null : c.pickPhoto),
          JournalAction('tag', s.addTag, c.busy ? null : addTag),
          JournalAction(
            'entryLock',
            s.entryLock,
            c.canSave && !c.busy
                ? () async {
                    if (await approveLock(context, s.lockAndSave) &&
                        context.mounted) {
                      await c.finish(
                        publish: true,
                        vault: vaultFor(context, c.repository.db),
                      );
                    }
                  }
                : null,
          ),
          OutlinedButton.icon(
            onPressed: c.canSave && !c.busy ? reflect : null,
            style: OutlinedButton.styleFrom(
              backgroundColor: context.tokens.background,
              disabledForegroundColor: context.tokens.muted,
            ),
            icon: DaybookIcon('editorSpark', color: context.tokens.muted),
            label: Text(s.reflect),
          ),
        ],
      ),
    );
  }
}

class _EditorFields extends StatelessWidget {
  const _EditorFields(this.c, this.prompt, this.addTag);
  final EditorCubit c;
  final bool prompt;
  final VoidCallback addTag;
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: T.edge),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.dateLine(c.date),
              style: context.type.bodySmall!.copyWith(
                color: context.tokens.muted,
              ),
            ),
            if (c.state.status == SaveState.saved)
              Text(s.draftSaved, style: context.type.labelMedium),
          ],
        ),
        NoteColorPicker(
          value: c.color,
          onChanged: c.busy ? null : (v) => c.change(color: v),
        ),
        const SizedBox(height: T.sm),
        _WritingPaper(c, prompt),
        const SizedBox(height: T.sm),
        Wrap(
          spacing: T.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final tag in c.tags)
              Tooltip(
                message: s.removeTag(tag),
                child: TagChip(
                  '#$tag',
                  onTap: c.busy ? null : () => c.removeTag(tag),
                ),
              ),
            OutlinedButton.icon(
              onPressed: c.busy ? null : addTag,
              icon: const DaybookIcon('add'),
              label: Text(s.addTag),
            ),
          ],
        ),
        const SizedBox(height: T.sm),
        Text(s.mood, style: context.type.titleSmall),
        const SizedBox(height: T.sm),
        MoodPicker(
          value: c.mood,
          onChanged: c.busy ? null : (v) => c.change(mood: v),
        ),
        if (c.draftId != null)
          TextButton(
            onPressed: c.busy
                ? null
                : () async {
                    if (await confirmRemoval(context, s.discard) &&
                        context.mounted) {
                      await c.finish(discard: true);
                    }
                  },
            child: Text(s.discard),
          ),
        const SizedBox(height: T.lg),
      ],
    );
  }
}
