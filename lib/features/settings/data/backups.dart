import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../../../core/db/database.dart';
import '../../../core/security/protection.dart';

typedef Json = Map<String, dynamic>;

class Backups {
  Backups(this.db, this.security);
  final DaybookDatabase db;
  final Protection security;
  static const version = 'daybook/1';
  static const maxSize = 128 * 1024 * 1024;

  Future<bool> hasLocks() async =>
      await (db.select(db.collections)
                ..where((c) => c.isLocked.equals(true))
                ..limit(1))
              .getSingleOrNull() !=
          null ||
      await (db.select(db.entries)
                ..where((e) => e.isLocked.equals(true))
                ..limit(1))
              .getSingleOrNull() !=
          null;

  Future<Uint8List> export({String? password}) async {
    if (password != null && password.length < 12) throw const FormatException();
    final salt = randomSalt();
    final wrap = password == null
        ? null
        : Envelope(SecretKey(await derive(password, salt)));
    final content = await db.transaction(() async {
      final locked = await hasLocks();
      if (locked && wrap == null) throw StateError('Protected backup required');
      final device = locked ? await security.envelope() : null;
      final folders = await db.select(db.collections).get();
      final ids = folders.where((c) => c.isLocked).map((c) => c.id).toSet();
      final rows = await db.select(db.entries).get();
      // The portable archive contains no device keys or PIN verifiers.
      return <String, dynamic>{
        'version': version,
        'folders': [
          for (final c in folders)
            if (c.isLocked)
              c
                  .copyWith(name: await device!.open(c.name, 'folder/${c.id}'))
                  .toJson()
            else
              c.toJson(),
        ],
        'entries': [
          for (final e in rows)
            if (e.isLocked || ids.contains(e.collectionId))
              e
                  .copyWith(body: await device!.open(e.body, 'entry/${e.id}'))
                  .toJson()
            else
              e.toJson(),
        ],
        'photos': [
          for (final p in await db.select(db.entryPhotos).get())
            {'id': p.entryId, 'image': base64Encode(p.bytes)},
        ],
        'tags': [for (final t in await db.select(db.tags).get()) t.toJson()],
        'links': [
          for (final link in await db.select(db.entryTags).get()) link.toJson(),
        ],
        'plans': [
          for (final plan in await db.select(db.planItems).get()) plan.toJson(),
        ],
        'reflections': [
          for (final item in await db.select(db.reflections).get())
            item.toJson(),
        ],
      };
    });
    final raw = jsonEncode(content);
    final result = utf8.encode(
      wrap == null
          ? raw
          : jsonEncode({
              'version': version,
              'salt': base64Encode(salt),
              'sealed': await wrap.seal(raw, version),
            }),
    );
    if (result.length > maxSize) throw const FormatException();
    return result;
  }

  Json parse(Uint8List bytes) {
    if (bytes.length > maxSize) throw const FormatException();
    final data = jsonDecode(utf8.decode(bytes)) as Json;
    if (data['version'] != version) throw const FormatException();
    return data;
  }

  Future<void> restore(
    Json input, {
    String? password,
    Future<bool> Function()? setupPin,
  }) async {
    if (input['version'] != version) throw const FormatException();
    final sealed = input.containsKey('sealed');
    var data = input;
    if (sealed) {
      final salt = base64Decode(input['salt'] as String);
      if (salt.length != 16 || password == null) throw const FormatException();
      final key = Envelope(SecretKey(await derive(password, salt)));
      data = parse(
        utf8.encode(await key.open(input['sealed'] as String, version)),
      );
    }
    List<Json> rows(String name) => (data[name] as List).cast<Json>();
    final folders = rows('folders').map(Collection.fromJson).toList();
    final entries = rows('entries').map(Entry.fromJson).toList();
    final locked = folders.where((f) => f.isLocked).map((f) => f.id).toSet();
    bool private(Entry e) => e.isLocked || locked.contains(e.collectionId);
    final protected = locked.isNotEmpty || entries.any(private);
    if (protected && sealed && !await security.configured && setupPin != null) {
      if (!await setupPin()) throw const FormatException();
    }
    if (protected && (!sealed || !await security.configured)) {
      throw StateError('PIN required');
    }
    final device = protected ? await security.envelope(create: true) : null;
    final byId = {for (final e in entries) e.id: e};
    final privateIds = <int>{};
    for (final e in entries) {
      if (e.id <= 0 ||
          e.draftOf != null &&
              (!e.draft ||
                  byId[e.draftOf]?.draft != false ||
                  byId[e.draftOf]?.collectionId != e.collectionId ||
                  byId[e.draftOf]?.isLocked != e.isLocked)) {
        throw const FormatException();
      }
      if (private(e)) {
        final packed = jsonDecode(e.body) as Json;
        if (e.title.isNotEmpty ||
            e.aiReflection != null ||
            packed['title'] is! String ||
            packed['body'] is! String ||
            packed['reflection'] != null && packed['reflection'] is! String ||
            packed['tags'] is! List) {
          throw const FormatException();
        }
        List<String>.from(packed['tags'] as List);
        for (final item in packed['plans'] as List? ?? []) {
          final plan = PlanItem.fromJson(item as Json);
          if (plan.sourceEntryId != e.id || plan.description.isEmpty) {
            throw const FormatException();
          }
        }
        if (packed['photo'] != null) base64Decode(packed['photo'] as String);
        privateIds.add(e.id);
      }
    }
    await db.transaction(() async {
      await _clear();
      for (final f in folders) {
        if (f.id <= 0 || f.name.trim().isEmpty) throw const FormatException();
        await db
            .into(db.collections)
            .insert(
              f.isLocked
                  ? f.copyWith(
                      name: await device!.seal(f.name, 'folder/${f.id}'),
                    )
                  : f,
            );
      }
      for (final e in [
        ...entries.where((e) => e.draftOf == null),
        ...entries.where((e) => e.draftOf != null),
      ]) {
        await db
            .into(db.entries)
            .insert(
              private(e)
                  ? e.copyWith(
                      body: await device!.seal(e.body, 'entry/${e.id}'),
                    )
                  : e,
            );
      }
      for (final t in rows('tags')) {
        await db.into(db.tags).insert(Tag.fromJson(t));
      }
      for (final l in rows('links')) {
        final link = EntryTag.fromJson(l);
        if (privateIds.contains(link.entryId)) throw const FormatException();
        await db.into(db.entryTags).insert(link);
      }
      for (final photo in rows('photos')) {
        final id = photo['id'] as int;
        if (privateIds.contains(id)) throw const FormatException();
        await db
            .into(db.entryPhotos)
            .insert(
              EntryPhoto(
                entryId: id,
                bytes: base64Decode(photo['image'] as String),
              ),
            );
      }
      for (final p in rows('plans')) {
        final plan = PlanItem.fromJson(p);
        if (privateIds.contains(plan.sourceEntryId)) {
          throw const FormatException();
        }
        await db.into(db.planItems).insert(plan);
      }
      for (final r in rows('reflections')) {
        await db.into(db.reflections).insert(Reflection.fromJson(r));
      }
    });
  }

  Future<void> erase() => db.transaction(_clear);
  Future<void> _clear() async {
    for (final table in <TableInfo<Table, dynamic>>[
      db.entryTags,
      db.entryPhotos,
      db.planItems,
      db.reflections,
      db.entries,
      db.tags,
      db.collections,
    ]) {
      await db.delete(table).go();
    }
  }
}
