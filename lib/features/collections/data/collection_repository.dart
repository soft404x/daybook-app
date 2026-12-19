import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';

class CollectionRepository {
  CollectionRepository(this.db);
  final DaybookDatabase db;

  Future<List<Collection>> list() => (db.select(
    db.collections,
  )..orderBy([(c) => OrderingTerm.asc(c.name)])).get();
  Stream<List<Collection>> watch() => (db.select(
    db.collections,
  )..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();
  Future<int> create(String name, NoteColor color) => db
      .into(db.collections)
      .insert(CollectionsCompanion.insert(name: name.trim(), color: color));
  Future<int> edit(int id, String name, NoteColor color) =>
      (db.update(
        db.collections,
      )..where((c) => c.id.equals(id) & c.isLocked.equals(false))).write(
        CollectionsCompanion(name: Value(name.trim()), color: Value(color)),
      );
  Future<int> delete(int id) => (db.delete(
    db.collections,
  )..where((c) => c.id.equals(id) & c.isLocked.equals(false))).go();
}

extension FolderContents on CollectionRepository {
  Stream<int> lockedCount() {
    final e = db.entries;
    final count = e.id.count();
    return (db.selectOnly(e)
          ..addColumns([count])
          ..where(e.isLocked.equals(true) & e.draft.equals(false)))
        .map((r) => r.read(count) ?? 0)
        .watchSingle();
  }

  Future<void> move(int entryId, int? destination) => db.transaction(() async {
    final c = db.collections;
    final e = db.entries;
    final target = destination == null
        ? null
        : await (db.select(c)..where(
                (r) => r.id.equals(destination) & r.isLocked.equals(false),
              ))
              .getSingleOrNull();
    if (destination != null && target == null) {
      throw StateError('Folder unavailable');
    }
    final source =
        await (db.select(e)..where(
              (r) =>
                  r.id.equals(entryId) &
                  r.draft.equals(false) &
                  r.isLocked.equals(false) &
                  (r.collectionId.isNull() |
                      r.collectionId.isInQuery(
                        db.selectOnly(c)
                          ..addColumns([c.id])
                          ..where(c.isLocked.equals(false)),
                      )),
            ))
            .getSingleOrNull();
    if (source == null) throw StateError('Entry unavailable');
    // Keep any unpublished changes in the same folder as their original.
    await (db.update(e)
          ..where((r) => r.id.equals(entryId) | r.draftOf.equals(entryId)))
        .write(EntriesCompanion(collectionId: Value(destination)));
  });
}
