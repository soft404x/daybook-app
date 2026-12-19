import 'dart:io';

import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/features/collections/data/collection_repository.dart';
import 'package:daybook/features/reflection/data/reflection_repository.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DaybookDatabase db;
  late JournalRepository journal;
  late CollectionRepository folders;
  late ReflectionRepository reflections;
  final day = DateTime(2026, 3, 1, 12);
  group('in-memory repositories', () {
    setUp(() {
      db = DaybookDatabase(NativeDatabase.memory());
      journal = JournalRepository(db);
      folders = CollectionRepository(db);
      reflections = ReflectionRepository(db);
    });
    tearDown(() => db.close());

    test(
      'version 1 creates an empty journal with foreign keys enabled',
      () async {
        expect(
          (await db.customSelect('PRAGMA user_version').getSingle())
              .data
              .values
              .single,
          1,
        );
        expect(
          (await db.customSelect('PRAGMA foreign_keys').getSingle())
              .data
              .values
              .single,
          1,
        );
        expect(await journal.watch().first, isEmpty);
        expect(await folders.watch().first, isEmpty);
      },
    );
    test(
      'draft becomes an entry and replaces links without duplicate tags',
      () async {
        final id = await journal.save(
          title: '',
          body: 'sample',
          color: NoteColor.mint,
          draft: true,
          createdAt: day,
          tags: [' #test ', 'Test', 'test', ''],
        );
        expect(await journal.tagsFor(id), ['test']);
        expect(await journal.watch().first, isEmpty);
        expect(await journal.activity().first, isEmpty);
        expect((await journal.watch(drafts: true).first).single.id, id);
        await journal.save(
          id: id,
          title: 'title',
          body: 'sample',
          color: NoteColor.blue,
          mood: Mood.good,
          tags: ['new'],
        );
        expect((await journal.watch().first).single.createdAt, day);
        expect((await journal.activity().first).single.mood, Mood.good);
        expect((await db.select(db.tags).get()).single.name, 'new');
        await journal.delete(id);
        expect(await db.select(db.entryTags).get(), isEmpty);
        expect(await db.select(db.tags).get(), isEmpty);
      },
    );
    test('failed save rolls back the entry and tag changes', () async {
      final id = await journal.save(
        title: 'before',
        body: '',
        color: NoteColor.pink,
        tags: ['first'],
      );
      Iterable<String> failing() sync* {
        yield 'second';
        throw StateError('test failure');
      }

      await expectLater(
        journal.save(
          id: id,
          title: 'after',
          body: '',
          color: NoteColor.grey,
          tags: failing(),
        ),
        throwsStateError,
      );
      expect((await journal.get(id))!.title, 'before');
      expect(await journal.tagsFor(id), ['first']);
    });
    test('deleting a folder preserves its entries', () async {
      final folder = await folders.create('Ideas', NoteColor.blue);
      final id = await journal.save(
        title: 'sample',
        body: '',
        color: NoteColor.grey,
        collectionId: folder,
      );
      expect((await journal.watch(collectionId: folder).first).single.id, id);
      await folders.delete(folder);
      expect((await journal.get(id))!.collectionId, isNull);
    });
    test('locked records are unavailable for ordinary access', () async {
      final folder = await folders.create('Locked', NoteColor.grey);
      final id = await journal.save(
        title: '',
        body: '',
        color: NoteColor.grey,
        collectionId: folder,
      );
      await db
          .update(db.collections)
          .write(const CollectionsCompanion(isLocked: Value(true)));
      expect(await journal.get(id), isNull);
      expect(await journal.watch().first, isEmpty);
      await expectLater(
        journal.save(id: id, title: '', body: '', color: NoteColor.grey),
        throwsStateError,
      );
      await expectLater(
        journal.save(
          title: '',
          body: '',
          collectionId: folder,
          color: NoteColor.grey,
        ),
        throwsStateError,
      );
      expect(await folders.delete(folder), 0);
      await db
          .update(db.collections)
          .write(const CollectionsCompanion(isLocked: Value(false)));
      await db
          .update(db.entries)
          .write(const EntriesCompanion(isLocked: Value(true)));
      await journal.delete(id);
      expect(await journal.get(id), isNull);
      expect(await db.select(db.entries).get(), hasLength(1));
    });
    test('week and day queries isolate results and deleting an entry clears linked actions', () async {
      final id = await journal.save(
        title: 'sample',
        body: '',
        color: NoteColor.yellow,
      );
      final r = await reflections.add(
        isoWeek: '2026-W09',
        type: InsightType.win,
        headline: 'sample',
        body: 'sample',
        action: 'sample',
      );
      await reflections.setStatus(r, InsightStatus.accepted);
      expect(
        (await reflections.week('2026-W09').first).single.status,
        InsightStatus.accepted,
      );
      expect(await reflections.week('2026-W10').first, isEmpty);
      final p = await reflections.addPlan('Walk', day, sourceEntryId: id);
      await reflections.check(p, true);
      expect((await reflections.plan(day).first).single.done, isTrue);
      expect(await reflections.plan(DateTime(2026, 3, 2)).first, isEmpty);
      await journal.delete(id);
      expect(await reflections.plan(day).first, isEmpty);
    });
  });
  test('reopening a file preserves entries without reseeding', () async {
    final dir = await Directory.systemTemp.createTemp('daybook_test_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File.fromUri(dir.uri.resolve('test.sqlite'));
    final first = DaybookDatabase(NativeDatabase(file));
    try {
      await JournalRepository(first)
          .save(title: 'test', body: '', color: NoteColor.blue);
    } finally {
      await first.close();
    }
    final second = DaybookDatabase(NativeDatabase(file));
    try {
      expect(
        (await JournalRepository(second).watch().first).single.title,
        'test',
      );
    } finally {
      await second.close();
    }
  });
  if (const bool.fromEnvironment('DAYBOOK_DEMO')) {
    test('opt-in demo is isolated in memory', () async {
      final demo = DaybookDatabase.open();

      expect(await JournalRepository(demo).watch().first, hasLength(3));
      await JournalRepository(demo)
          .save(title: 'test', body: '', color: NoteColor.grey);
      await demo.close();
      final other = DaybookDatabase.open();
      addTearDown(other.close);
      expect(await JournalRepository(other).watch().first, hasLength(3));
    });
  }
}
