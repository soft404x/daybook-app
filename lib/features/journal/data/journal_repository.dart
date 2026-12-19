import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';
import '../../insights/domain/statistics.dart';

class JournalRepository {
  JournalRepository(this.db);
  final DaybookDatabase db;

  // Until encrypted access is available, exclude both kinds of locked content.
  Expression<bool> _visible(Entries e) =>
      e.isLocked.equals(false) &
      (e.collectionId.isNull() |
          e.collectionId.isInQuery(
            db.selectOnly(db.collections)
              ..addColumns([db.collections.id])
              ..where(db.collections.isLocked.equals(false)),
          ));

  Stream<List<Entry>> watch({
    bool drafts = false,
    int? collectionId,
    DateTime? start,
    DateTime? end,
  }) {
    final q = db.select(db.entries)
      ..where((e) => _visible(e) & e.draft.equals(drafts));
    if (collectionId != null) {
      q.where((e) => e.collectionId.equals(collectionId));
    }
    if (start != null) q.where((e) => e.createdAt.isBiggerOrEqualValue(start));
    if (end != null) q.where((e) => e.createdAt.isSmallerThanValue(end));
    return (q..orderBy([
          (e) => OrderingTerm.desc(e.createdAt),
          (e) => OrderingTerm.desc(e.id),
        ]))
        .watch();
  }

  Future<Entry?> get(int id) => (db.select(
    db.entries,
  )..where((e) => _visible(e) & e.id.equals(id))).getSingleOrNull();

  Stream<List<Activity>> activity() {
    final e = db.entries;
    return (db.selectOnly(e)
          ..addColumns([e.createdAt, e.mood])
          ..where(e.draft.equals(false)))
        .map(
          (row) => (
            createdAt: row.read(e.createdAt)!,
            mood: row.readWithConverter(e.mood),
            draft: false,
          ),
        )
        .watch();
  }

  Future<List<String>> tagsFor(int id) async {
    final t = db.tags, l = db.entryTags, e = db.entries;
    final rows =
        await (db.select(t).join([
                innerJoin(l, l.tagId.equalsExp(t.id)),
                innerJoin(e, e.id.equalsExp(l.entryId)),
              ])
              ..where(l.entryId.equals(id) & _visible(e))
              ..orderBy([OrderingTerm.asc(t.name)]))
            .get();
    return rows.map((r) => r.readTable(t).name).toList();
  }

  Future<int> save({
    int? id,
    required String title,
    required String body,
    required NoteColor color,
    Mood? mood,
    DateTime? createdAt,
    int? collectionId,
    bool draft = false,
    Iterable<String> tags = const [],
  }) => db.transaction(() async {
    final previous = id == null ? null : await get(id);
    if (id != null && previous == null) throw StateError('Entry unavailable');
    if (collectionId != null) {
      final folder =
          await (db.select(db.collections)..where(
                (c) => c.id.equals(collectionId) & c.isLocked.equals(false),
              ))
              .getSingleOrNull();
      if (folder == null) throw StateError('Collection unavailable');
    }
    final now = DateTime.now();
    final data = EntriesCompanion.insert(
      title: title,
      body: body,
      noteColor: color,
      mood: Value(mood),
      createdAt: createdAt ?? previous?.createdAt ?? now,
      updatedAt: now,
      collectionId: Value(collectionId),
      draft: Value(draft),
      aiReflection:
          previous?.body == body &&
              previous?.title == title &&
              previous?.mood == mood
          ? const Value.absent()
          : const Value(null),
    );
    final entryId = id ?? await db.into(db.entries).insert(data);
    if (id != null) {
      await (db.update(db.entries)..where((e) => e.id.equals(id))).write(data);
      await (db.delete(db.entryTags)..where((l) => l.entryId.equals(id))).go();
    }
    for (final name
        in tags
            .map((s) => s.trim().replaceFirst(RegExp(r'^#+'), '').trim())
            .where((s) => s.isNotEmpty)
            .toSet()) {
      await db
          .into(db.tags)
          .insert(
            TagsCompanion.insert(name: name),
            mode: InsertMode.insertOrIgnore,
          );
      final tag = await (db.select(
        db.tags,
      )..where((t) => t.name.equals(name))).getSingle();
      await db
          .into(db.entryTags)
          .insert(
            EntryTagsCompanion.insert(entryId: entryId, tagId: tag.id),
            mode: InsertMode.insertOrIgnore,
          );
    }
    await _pruneTags();
    return entryId;
  });

  Future<void> delete(int id) => db.transaction(() async {
    await (db.delete(
      db.entries,
    )..where((e) => e.id.equals(id) & _visible(e))).go();
    await _pruneTags();
  });

  Future<int> _pruneTags() =>
      (db.delete(db.tags)..where(
            (t) => t.id.isNotInQuery(
              db.selectOnly(db.entryTags)..addColumns([db.entryTags.tagId]),
            ),
          ))
          .go();
}
