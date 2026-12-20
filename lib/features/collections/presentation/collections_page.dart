import '../../../core/security/locked_notes.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../shared/widgets/controls.dart';
import '../../../shared/widgets/entry_grid.dart';
import '../../../shared/widgets/journal_ui.dart';
import 'collections_cubit.dart';
import 'folder_actions.dart';
import 'folder_grid.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key, required this.focus});
  final bool focus;
  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void reset() {
    search.clear();
    final cubit = context.read<CollectionsCubit>();
    cubit.search('');
    cubit.filter(LibraryFilter.all);
  }

  void back() {
    final cubit = context.read<CollectionsCubit>();
    if (cubit.state.folder != null) {
      search.clear();
      cubit.open(null);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/journal');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionsCubit>();
    final state = cubit.state;
    final s = context.strings;
    final folder = state.folder;
    void write() =>
        context.push(folder == null ? '/write' : '/write?folder=${folder.id}');
    return PopScope(
      canPop: folder == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          tooltip: s.newEntry,
          onPressed: write,
          child: const DaybookIcon('plus', color: T.white),
        ),
        body: SafeArea(
          child: state.failed
              ? LoadProblem(cubit.reload)
              : state.loading
              ? const NoteSkeleton()
              : CustomScrollView(
                  key: ValueKey(folder?.id),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        T.edge,
                        T.md,
                        T.edge,
                        T.md,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Header(state, back),
                            const SizedBox(height: T.xs),
                            _searchField(cubit, state),
                            const SizedBox(height: T.sm),
                            _Filters(state),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        T.pageInset,
                        T.xs,
                        T.pageInset,
                        T.bottomSpace,
                      ),
                      sliver: _results(state, write),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _searchField(CollectionsCubit cubit, LibraryState state) {
    final folder = state.folder;
    final s = context.strings;
    return TextField(
      controller: search,
      autofocus: widget.focus && folder == null,
      onChanged: cubit.search,
      textInputAction: TextInputAction.search,
      style: context.type.bodyMedium,
      decoration: InputDecoration(
        filled: true,
        fillColor: context.tokens.surface,
        hintText: s.searchHint,
        hintStyle: context.type.bodyMedium!.copyWith(
          color: context.tokens.muted,
        ),
        prefixIcon: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DaybookIcon('find', color: context.tokens.muted),
        ),
        suffixIcon: state.query.isEmpty
            ? null
            : JournalAction('close', s.clearFilter, reset),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.pill),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _results(LibraryState state, VoidCallback write) {
    final s = context.strings;
    if (state.browsing) return FolderGrid(state);
    if (state.filter == LibraryFilter.locked) {
      return SliverMainAxisGroup(
        slivers: [
          if (state.locked > 0)
            SliverToBoxAdapter(
              child: FilledButton(
                onPressed: () => showPrivate(
                  context,
                  context.read<CollectionsCubit>().repository.db,
                ),
                child: Text(s.viewLocked),
              ),
            ),
          if (state.folders.isNotEmpty)
            FolderGrid(state)
          else if (state.locked == 0)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Text(s.noLocked, textAlign: TextAlign.center),
                  TextButton(onPressed: reset, child: Text(s.clearFilter)),
                ],
              ),
            ),
        ],
      );
    }
    if (state.entries.isNotEmpty) return EntryGrid(state.entries);
    final empty =
        state.folder != null &&
        state.query.isEmpty &&
        state.filter == LibraryFilter.all;
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Text(empty ? s.emptyFolder : s.noMatches),
          TextButton(
            onPressed: empty ? write : reset,
            child: Text(empty ? s.newEntry : s.clearFilter),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.state, this.back);
  final LibraryState state;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionsCubit>();
    final folder = state.folder;
    final s = context.strings;
    return Row(
      children: [
        if (folder != null)
          JournalAction(
            'back',
            MaterialLocalizations.of(context).backButtonTooltip,
            back,
          ),
        Expanded(
          child: Text(
            folder?.name ?? s.collections,
            style: context.type.headlineMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        PopupMenuButton<LibrarySort>(
          tooltip: s.sort,
          icon: const DaybookIcon('sort'),
          initialValue: state.sort,
          onSelected: cubit.sort,
          itemBuilder: (_) => [
            for (final (value, label) in [
              (LibrarySort.newest, s.newest),
              (LibrarySort.oldest, s.oldest),
              (LibrarySort.name, s.byName),
              if (state.browsing) (LibrarySort.count, s.byCount),
            ])
              PopupMenuItem(value: value, child: Text(label)),
          ],
        ),
        if (folder != null)
          PopupMenuButton<String>(
            tooltip: s.more,
            icon: const DaybookIcon('more'),
            onSelected: (action) => action == 'lock'
                ? lockItem(
                    context,
                    cubit.repository.db,
                    folder.id,
                    folder: true,
                  )
                : action == 'edit'
                ? editFolder(context, cubit.repository, folder)
                : deleteFolder(context, cubit.repository, folder),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(s.editFolder)),
              PopupMenuItem(value: 'lock', child: Text(s.lockFolder)),
              PopupMenuItem(value: 'delete', child: Text(s.deleteFolder)),
            ],
          ),
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters(this.state);
  final LibraryState state;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionsCubit>();
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: T.sm,
          children: [
            for (final (value, label) in [
              (LibraryFilter.all, s.all),
              (LibraryFilter.tags, s.tags),
              (LibraryFilter.moods, s.moods),
              if (state.folder == null) (LibraryFilter.locked, s.locked),
            ])
              Semantics(
                selected: state.filter == value,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: state.filter == value
                        ? context.tokens.ink
                        : context.tokens.surface,
                    foregroundColor: state.filter == value
                        ? context.tokens.background
                        : context.tokens.ink,
                    minimumSize: const Size(T.target, T.target),
                    padding: const EdgeInsets.symmetric(horizontal: T.edge),
                  ),
                  onPressed: () => cubit.filter(value),
                  child: Text(label),
                ),
              ),
          ],
        ),
        if (state.filter == LibraryFilter.tags)
          Wrap(
            spacing: T.sm,
            children: [
              for (final tag in state.tags)
                ChoiceChip(
                  label: Text('#$tag'),
                  selected: state.tag == tag,
                  onSelected: (_) => cubit.selectTag(tag),
                ),
            ],
          ),
        if (state.filter == LibraryFilter.moods)
          MoodPicker(value: state.mood, onChanged: cubit.selectMood),
      ],
    );
  }
}
