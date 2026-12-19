import 'dart:typed_data';

import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/entry_editor/presentation/editor_cubit.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'schema upgrade keeps version 1 journal text and supports edit drafts',
    () async {
      final db = DaybookDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('PRAGMA user_version=1');
            sqlite.execute(
              'CREATE TABLE entries (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, body TEXT NOT NULL, mood TEXT, note_color TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, is_locked INTEGER NOT NULL DEFAULT 0, collection_id INTEGER, ai_reflection TEXT, draft INTEGER NOT NULL DEFAULT 0)',
            );
            sqlite.execute(
              "INSERT INTO entries(title,body,note_color,created_at,updated_at) VALUES ('original','sample','mint',1,1)",
            );
          },
        ),
      );
      addTearDown(db.close);
      final original = await db.select(db.entries).getSingle();
      expect(original.title, 'original');
      expect(original.draftOf, isNull);
      expect(await db.select(db.entryPhotos).get(), isEmpty);
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle())
            .data
            .values
            .single,
        2,
      );
    },
  );
  group('editor', () {
    late DaybookDatabase db;
    late JournalRepository repo;
    setUp(() {
      db = DaybookDatabase(NativeDatabase.memory());
      repo = JournalRepository(db);
    });
    tearDown(() => db.close());
    test('closing an edit keeps original tags and photo, resuming and discarding removes only the draft', () async {
      final bytes = Uint8List.fromList([2, 1, 0]);
      final id = await repo.save(
        title: 'Original',
        body: 'Test',
        color: NoteColor.blue,
        photo: Value(bytes),
        tags: ['first'],
      );
      final editor = EditorCubit(repo, await repo.load(id));
      addTearDown(editor.close);
      editor.change(title: 'Edit');
      editor.removeTag('first');
      editor.addTag('new');
      editor.removePhoto();
      await editor.finish();
      final original = await repo.load(id);
      expect(original.entry.title, 'Original');
      expect(original.tags, ['first']);
      expect(original.photo, bytes);
      final draft = await repo.load(id, resume: true);
      expect(draft.entry.title, 'Edit');
      expect(draft.entry.draftOf, id);
      expect(draft.photo, isNull);
      expect(draft.tags, ['new']);
      final resumed = EditorCubit(repo, draft);
      addTearDown(resumed.close);
      await resumed.finish(discard: true);
      expect(await repo.watch(drafts: true).first, isEmpty);
      expect((await repo.load(id)).photo, bytes);
    });
    test(
      'saving while an autosave is queued publishes once and retains date',
      () async {
        final id = await repo.save(
          title: 'First',
          body: '',
          createdAt: DateTime(2025),
          color: NoteColor.mint,
        );
        final editor = EditorCubit(repo, await repo.load(id));
        addTearDown(editor.close);
        editor.change(body: 'a');
        await editor.flush();
        editor.change(body: 'latest', mood: Mood.good);
        await Future.wait([editor.flush(), editor.finish(publish: true)]);
        expect(editor.state.status, SaveState.done);
        final entry = (await repo.watch().first).single;
        expect(entry.id, id);
        expect(entry.body, 'latest');
        expect(entry.createdAt, DateTime(2025));
        expect(await repo.watch(drafts: true).first, isEmpty);
      },
    );
    test('failed save stays open and can retry', () async {
      final editor = EditorCubit(repo, null);
      addTearDown(editor.close);
      editor.change(body: 'sample');
      await db.customStatement(
        "CREATE TRIGGER deny_insert BEFORE INSERT ON entries BEGIN SELECT RAISE(ABORT,'test'); END",
      );
      await editor.finish(publish: true);
      expect(editor.state.status, SaveState.failed);
      await db.customStatement('DROP TRIGGER deny_insert');
      await editor.finish(publish: true);
      expect(editor.state.status, SaveState.done);
      expect((await repo.watch().first).single.body, 'sample');
    });
  });
}
