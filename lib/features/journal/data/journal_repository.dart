import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/security/vault.dart';
import '../../../core/utils/iso_week.dart';
import '../../../shared/models/note.dart';
import '../../insights/domain/statistics.dart';

typedef EntryDetails = ({Entry entry, List<String> tags, Uint8List? photo});

class JournalRepository {
  JournalRepository(this.db);
  final DaybookDatabase db;

  Future<List<Entry>> published() =>
      (db.select(db.entries)
            ..where((e) => _visible(e) & e.draft.equals(false))
            ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
          .get();

  // Ordinary queries never decrypt private records.
  Expression<bool> _visible(Entries e) =>
      e.isLocked.equals(false) &
      (e.collectionId.isNull() |
          e.collectionId.isInQuery(
            db.selectOnly(db.collections)
              ..addColumns([db.collections.id])
              ..where(db.collections.isLocked.equals(false)),
          ));

  Stream<Map<Entry, Set<String>>> searchable() {
    final e = db.entries, l = db.entryTags, t = db.tags;
    final query =
        db.select(e).join([
            leftOuterJoin(l, l.entryId.equalsExp(e.id), useColumns: false),
            leftOuterJoin(t, t.id.equalsExp(l.tagId)),
          ])
          ..where(_visible(e) & e.draft.equals(false))
          ..orderBy([OrderingTerm.desc(e.createdAt), OrderingTerm.desc(e.id)]);
    return query.watch().map((rows) {
      final result = <Entry, Set<String>>{};
      for (final row in rows) {
        final tags = result.putIfAbsent(row.readTable(e), () => <String>{});
        final tag = row.readTableOrNull(t);
        if (tag != null) tags.add(tag.name);
      }
      return result;
    });
  }

  Stream<List<Entry>> timeline() =>
      (db.select(db.entries)
            ..where(_visible)
            ..orderBy([
              (e) => OrderingTerm.desc(e.draft),
              (e) => OrderingTerm.desc(e.createdAt),
              (e) => OrderingTerm.desc(e.id),
            ]))
          .watch();

  Future<EntryDetails> load(int id, {bool resume = false}) => db.transaction(
    () async {
      final original = await get(id);
      if (original == null) throw StateError('Unavailable entry');
      final edit = resume && !original.draft
          ? await (db.select(db.entries)
                  ..where((e) => e.draftOf.equals(id) & _visible(e)))
                .getSingleOrNull()
          : null;
      final entry = edit ?? original;
      final photo = await (db.select(
        db.entryPhotos,
      )..where((p) => p.entryId.equals(entry.id))).getSingleOrNull();
      return (entry: entry, tags: await tagsFor(entry.id), photo: photo?.bytes);
    },
  );

  Future<List<Entry>> period(DateTime start, DateTime end) =>
      (db.select(db.entries)
            ..where(
              (e) =>
                  _visible(e) &
                  e.draft.equals(false) &
                  e.createdAt.isBiggerOrEqualValue(start) &
                  e.createdAt.isSmallerThanValue(end),
            )
            ..orderBy([
              (e) => OrderingTerm.desc(e.createdAt),
              (e) => OrderingTerm.desc(e.id),
            ]))
          .get();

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
          ..where(e.draft.equals(false) & _visible(e)))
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
    Vault? lockWith,
    String? reflection,
    int? id,
    required String title,
    required String body,
    required NoteColor color,
    Mood? mood,
    DateTime? createdAt,
    int? collectionId,
    bool draft = false,
    int? draftOf,
    int? replaceDraft,
    Value<Uint8List?> photo = const Value.absent(),
    Iterable<String> tags = const [],
  }) => db.transaction(() async {
    if (draftOf != null && (!draft || (await get(draftOf))?.draft != false)) {
      throw StateError('Invalid draft source');
    }
    if (replaceDraft != null) {
      final old = await get(replaceDraft);
      if (draft ||
          old == null ||
          !old.draft ||
          old.draftOf != id ||
          id == null) {
        throw StateError('Invalid edit draft');
      }
    }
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
      draftOf: Value(draftOf),
      aiReflection: reflection != null
          ? Value(reflection)
          : previous?.body == body &&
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
    if (photo.present) {
      final bytes = photo.value;
      if (bytes == null) {
        await (db.delete(
          db.entryPhotos,
        )..where((p) => p.entryId.equals(entryId))).go();
      } else {
        await db
            .into(db.entryPhotos)
            .insertOnConflictUpdate(
              EntryPhotosCompanion.insert(
                entryId: Value(entryId),
                bytes: bytes,
              ),
            );
      }
    }
    if (replaceDraft != null) {
      await (db.delete(
        db.entries,
      )..where((e) => e.id.equals(replaceDraft))).go();
    }
    if (!draft) await _invalidate(createdAt ?? previous?.createdAt ?? now);
    await _pruneTags();
    if (lockWith != null) await lockWith.setEntry(entryId, true);
    return entryId;
  });

  Future<void> _invalidate(DateTime day) => (db.delete(
    db.reflections,
  )..where((r) => r.isoWeek.equals(isoWeek(day.toLocal())))).go();
  Future<void> storeReflection(Entry original, String value) =>
      db.transaction(() async {
        final current = await get(original.id);
        if (current != original) throw StateError('Entry changed');
        await (db.update(db.entries)..where((e) => e.id.equals(original.id)))
            .write(EntriesCompanion(aiReflection: Value(value)));
      });
  Future<void> delete(int id) => db.transaction(() async {
    final old = await get(id);
    if (old != null && !old.draft) await _invalidate(old.createdAt);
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
