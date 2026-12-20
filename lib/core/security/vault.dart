import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';
import '../utils/iso_week.dart';
import 'protection.dart';

typedef ProtectedNote = ({
  Entry entry,
  List<String> tags,
  Uint8List? photo,
  List<PlanItem> plans,
});

class Vault {
  Vault(this.db, this.security);
  final DaybookDatabase db;
  final Protection security;
  Future<List<Entry>> _members(int folder) => (db.select(
    db.entries,
  )..where((e) => e.collectionId.equals(folder))).get();
  Future<Entry> _row(int id) =>
      (db.select(db.entries)..where((e) => e.id.equals(id))).getSingle();

  Future<void> setEntry(int id, bool locked) => db.transaction(() async {
    final key = await security.envelope(create: locked);
    final source = await _row(id);
    final mainId = source.draftOf ?? id;
    final rows = await (db.select(
      db.entries,
    )..where((e) => e.id.equals(mainId) | e.draftOf.equals(mainId))).get();
    for (final row in rows) {
      if (row.isLocked == locked) continue;
      if (row.collectionId != null) {
        final folder = await (db.select(
          db.collections,
        )..where((c) => c.id.equals(row.collectionId!))).getSingle();
        if (folder.isLocked) throw StateError('Unlock the folder first');
      }
      if (locked) {
        await _seal(row, key, true);
      } else {
        await _restore(row, key);
      }
    }
  });

  Future<String> folderName(int id) async {
    final row = await (db.select(
      db.collections,
    )..where((f) => f.id.equals(id) & f.isLocked.equals(true))).getSingle();
    return (await security.envelope()).open(row.name, 'folder/$id');
  }

  Future<void> setFolder(int id, bool locked) => db.transaction(() async {
    final folder = await (db.select(
      db.collections,
    )..where((c) => c.id.equals(id))).getSingle();
    if (folder.isLocked == locked) return;
    final key = await security.envelope(create: locked);
    final name = locked
        ? await key.seal(folder.name, 'folder/$id')
        : await key.open(folder.name, 'folder/$id');
    for (final row in await _members(id)) {
      if (row.isLocked) continue;
      if (locked) {
        await _seal(row, key, false);
      } else {
        await _restore(row, key);
      }
    }
    await (db.update(db.collections)..where((c) => c.id.equals(id))).write(
      CollectionsCompanion(name: Value(name), isLocked: Value(locked)),
    );
  });

  Future<void> _seal(Entry row, Envelope key, bool individual) async {
    final id = row.id;
    final plans = await (db.select(
      db.planItems,
    )..where((p) => p.sourceEntryId.equals(row.id))).get();
    if (!row.draft) {
      await (db.delete(
        db.reflections,
      )..where((r) => r.isoWeek.equals(isoWeek(row.createdAt.toLocal())))).go();
    }
    await (db.delete(
      db.planItems,
    )..where((p) => p.sourceEntryId.equals(row.id))).go();
    final tags = db.tags, links = db.entryTags;
    final names =
        await (db.select(tags).join([
              innerJoin(links, links.tagId.equalsExp(tags.id)),
            ])..where(links.entryId.equals(id)))
            .map((r) => r.readTable(tags).name)
            .get();
    final image = await (db.select(
      db.entryPhotos,
    )..where((p) => p.entryId.equals(id))).getSingleOrNull();
    final packed = jsonEncode({
      'title': row.title,
      'body': row.body,
      'reflection': row.aiReflection,
      'plans': [for (final p in plans) p.toJson()],
      'tags': names,
      'photo': image == null ? null : base64Encode(image.bytes),
    });
    final sealed = await key.seal(packed, 'entry/$id');
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        title: const Value(''),
        body: Value(sealed),
        aiReflection: const Value(null),
        isLocked: Value(individual),
      ),
    );
    await (db.delete(db.entryPhotos)..where((p) => p.entryId.equals(id))).go();
    await (db.delete(links)..where((l) => l.entryId.equals(id))).go();
    await (db.delete(tags)..where(
          (t) => t.id.isNotInQuery(
            db.selectOnly(links)..addColumns([links.tagId]),
          ),
        ))
        .go();
  }

  Future<ProtectedNote> _read(Entry row, Envelope key) async {
    final data = jsonDecode(await key.open(row.body, 'entry/${row.id}')) as Map;
    return (
      entry: row.copyWith(
        title: data['title'] as String,
        body: data['body'] as String,
        aiReflection: Value(data['reflection'] as String?),
      ),
      plans: [
        for (final item in data['plans'] as List? ?? [])
          PlanItem.fromJson(item as Map<String, dynamic>),
      ],
      tags: List<String>.from(data['tags'] as List),
      photo: data['photo'] == null
          ? null
          : base64Decode(data['photo'] as String),
    );
  }

  Future<List<ProtectedNote>> readLocked({int? folder}) async {
    final key = await security.envelope();
    final rows =
        await (db.select(db.entries)
              ..where(
                (e) => folder == null
                    ? e.isLocked.equals(true) &
                          (e.collectionId.isNull() |
                              e.collectionId.isInQuery(
                                db.selectOnly(db.collections)
                                  ..addColumns([db.collections.id])
                                  ..where(
                                    db.collections.isLocked.equals(false),
                                  ),
                              ))
                    : e.collectionId.equals(folder),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
            .get();
    return [for (final row in rows) await _read(row, key)];
  }

  Future<void> _restore(Entry row, Envelope key) async {
    final data = await _read(row, key);
    final id = row.id;
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        title: Value(data.entry.title),
        body: Value(data.entry.body),
        aiReflection: Value(data.entry.aiReflection),
        isLocked: const Value(false),
      ),
    );
    for (final p in data.plans) {
      await db
          .into(db.planItems)
          .insert(
            PlanItemsCompanion.insert(
              description: p.description,
              forDate: p.forDate,
              done: Value(p.done),
              sourceEntryId: Value(id),
            ),
          );
    }
    if (data.photo != null) {
      await db
          .into(db.entryPhotos)
          .insert(EntryPhoto(entryId: id, bytes: data.photo!));
    }
    for (final name in data.tags) {
      await db
          .into(db.tags)
          .insert(
            TagsCompanion.insert(name: name),
            mode: InsertMode.insertOrIgnore,
          );
      final tag = await (db.select(
        db.tags,
      )..where((t) => t.name.equals(name))).getSingle();
      await db.into(db.entryTags).insert(EntryTag(entryId: id, tagId: tag.id));
    }
  }
}
