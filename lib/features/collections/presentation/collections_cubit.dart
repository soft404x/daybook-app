import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../journal/data/journal_repository.dart';
import '../data/collection_repository.dart';

enum LibraryFilter { all, tags, moods, locked }

enum LibrarySort { newest, oldest, name, count }

class LibraryState {
  const LibraryState({
    this.loading = false,
    this.failed = false,
    this.folders = const [],
    this.entries = const [],
    this.tags = const [],
    this.counts = const {},
    this.locked = 0,
    this.filter = LibraryFilter.all,
    this.sort = LibrarySort.newest,
    this.query = '',
    this.folder,
    this.tag,
    this.mood,
  });
  final bool loading, failed;
  final List<Collection> folders;
  final List<Entry> entries;
  final Map<int, int> counts;
  final List<String> tags;
  final int locked;
  final LibraryFilter filter;
  final LibrarySort sort;
  final String query;
  final Collection? folder;
  final String? tag;
  final Mood? mood;
  bool get browsing =>
      folder == null && query.isEmpty && filter == LibraryFilter.all;
}

class CollectionsCubit extends Cubit<LibraryState> {
  CollectionsCubit(this.repository, this.journal, this.moodNames)
    : super(const LibraryState(loading: true)) {
    reload();
  }
  final CollectionRepository repository;
  final JournalRepository journal;
  final Map<Mood, String> moodNames;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  List<Collection>? _folders;
  Map<Entry, Set<String>>? _items;
  int _locked = 0;
  int? _folder;
  String _query = '';
  LibraryFilter _filter = LibraryFilter.all;
  LibrarySort _sort = LibrarySort.newest;
  String? _tag;
  Mood? _mood;

  void _stop() {
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    _subscriptions.clear();
  }

  void reload() {
    _stop();
    _folders = null;
    _items = null;
    emit(const LibraryState(loading: true));
    void error(Object _) {
      _stop();
      if (!isClosed) emit(const LibraryState(failed: true));
    }

    _subscriptions.add(
      repository.watch().listen((v) {
        _folders = v;
        _show();
      }, onError: error),
    );
    _subscriptions.add(
      journal.searchable().listen((v) {
        _items = v;
        _show();
      }, onError: error),
    );
    _subscriptions.add(
      repository.lockedCount().listen((v) {
        _locked = v;
        _show();
      }, onError: error),
    );
  }

  void search(String text) {
    _query = text.trim().toLowerCase();
    _show();
  }

  void filter(LibraryFilter value) {
    _filter = value;
    _tag = null;
    _mood = null;
    _show();
  }

  void sort(LibrarySort value) {
    _sort = value;
    _show();
  }

  void selectTag(String name) {
    _tag = _tag == name ? null : name;
    _show();
  }

  void selectMood(Mood mood) {
    _mood = _mood == mood ? null : mood;
    _show();
  }

  void open(Collection? folder) {
    if (folder?.isLocked == true) return;
    _folder = folder?.id;
    _query = '';
    filter(LibraryFilter.all);
  }

  void _show() {
    final items = _items, folders = _folders;
    if (items == null || folders == null || isClosed) return;
    final folder = folders
        .where((f) => f.id == _folder && !f.isLocked)
        .firstOrNull;
    _folder = folder?.id;
    final counts = <int, int>{};
    final tags = <String>{};
    final entries = <Entry>[];
    for (final pair in items.entries) {
      final item = pair.key;
      final id = item.collectionId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
      if (_folder != null && id != _folder) continue;
      tags.addAll(pair.value);
      if (_filter == LibraryFilter.locked) continue;
      if (_filter == LibraryFilter.tags &&
          (pair.value.isEmpty || _tag != null && !pair.value.contains(_tag))) {
        continue;
      }
      if (_filter == LibraryFilter.moods &&
          (item.mood == null || _mood != null && item.mood != _mood)) {
        continue;
      }
      if (_query.isNotEmpty &&
          ![
            item.title,
            item.body,
            ...pair.value.map((t) => '#$t'),
            if (item.mood != null) moodNames[item.mood]!,
          ].any((v) => v.toLowerCase().contains(_query))) {
        continue;
      }
      entries.add(item);
    }
    final visible = folders
        .where((f) => _filter != LibraryFilter.locked || f.isLocked)
        .toList();
    switch (_sort) {
      case LibrarySort.newest:
        visible.sort((a, b) => b.id.compareTo(a.id));
      case LibrarySort.oldest:
        visible.sort((a, b) => a.id.compareTo(b.id));
      case LibrarySort.name:
        entries.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case LibrarySort.count:
        visible.sort(
          (a, b) => (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0),
        );
    }
    emit(
      LibraryState(
        folders: visible,
        folder: folder,
        counts: counts,
        entries: _sort == LibrarySort.oldest
            ? entries.reversed.toList()
            : entries,
        tags: tags.toList()..sort(),
        tag: _tag,
        mood: _mood,
        locked: _locked,
        query: _query,
        filter: _filter,
        sort: _sort,
      ),
    );
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
