import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../shared/models/note.dart';

class CollectionRepository {
  CollectionRepository(this.db);
  final DaybookDatabase db;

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
