import 'package:daybook/core/db/database.dart';
import 'package:daybook/features/calendar/presentation/calendar_cubit.dart';
import 'package:daybook/features/collections/data/collection_repository.dart';
import 'package:daybook/features/collections/presentation/collections_cubit.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DaybookDatabase db;
  late JournalRepository journal;
  late CollectionRepository folders;
  setUp(() {
    db = DaybookDatabase(NativeDatabase.memory());
    journal = JournalRepository(db);
    folders = CollectionRepository(db);
  });
  tearDown(() => db.close());
  test('Calendar clamps leap month, groups by local date and uses latest rated mood', () async {
    for (final hour in [0, 10, 23, 24]) {
      await journal.save(
        title: 'Sample',
        body: '',
        color: NoteColor.blue,
        createdAt: DateTime(2024, 2, 29, hour),
        mood: hour == 23
            ? null
            : hour == 10
            ? Mood.good
            : Mood.low,
      );
    }
    final cubit = CalendarCubit(journal, initial: DateTime(2024, 1, 31));
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((s) => s.days != null);
    cubit.step(1);
    final feb = await cubit.stream.firstWhere((s) => s.days != null);
    expect(feb.selected, DateTime(2024, 2, 29));
    expect(feb.entries, hasLength(3));
    expect(feb.mood(29), Mood.good);
    cubit.step(1);
    await cubit.stream.firstWhere((s) => s.days != null);
    cubit.select(1);
    expect(cubit.state.entries, hasLength(1));
    cubit.load(DateTime(2025, 1, 1));
    cubit.step(-1);
    expect(cubit.state.selected, DateTime(2024, 12, 1));
  });
  test('Search combines title, body, tags and localized moods without exposing drafts or locked records', () async {
    final folder = await folders.create('Projects', NoteColor.grey);
    final locked = await folders.create('Other', NoteColor.pink);
    final id = await journal.save(
      title: 'Sunrise',
      body: 'សួស្តី',
      color: NoteColor.pink,
      collectionId: folder,
      tags: ['ideas', 'blue'],
      mood: Mood.good,
    );
    await journal.save(
      title: 'hidden',
      body: '',
      color: NoteColor.blue,
      draft: true,
      tags: ['secret-tag'],
    );
    await journal.save(
      title: 'hidden',
      body: '',
      color: NoteColor.grey,
      collectionId: locked,
      tags: ['secret-tag'],
    );
    await (db.update(db.collections)..where((c) => c.id.equals(locked))).write(
      const CollectionsCompanion(isLocked: Value(true)),
    );
    final privateId = await journal.save(
      title: 'hidden',
      body: '',
      color: NoteColor.grey,
    );
    await (db.update(db.entries)..where((e) => e.id.equals(privateId))).write(
      const EntriesCompanion(isLocked: Value(true)),
    );
    final cubit = CollectionsCubit(folders, journal, {Mood.good: 'ល្អ'});
    addTearDown(cubit.close);
    await cubit.stream.firstWhere((s) => !s.loading && s.locked == 1);
    expect(cubit.state.counts, {folder: 1});
    expect(cubit.state.tags, ['blue', 'ideas']);
    for (final term in ['SUN', 'សួស្តី', '#Ideas', 'blue', 'ល្អ']) {
      cubit.search(term);
      expect(cubit.state.entries.single.id, id);
    }
    cubit.search('hidden');
    expect(cubit.state.entries, isEmpty);
    cubit.search('');
    cubit.filter(LibraryFilter.tags);
    cubit.selectTag('ideas');
    expect(cubit.state.entries.single.id, id);
    cubit.filter(LibraryFilter.moods);
    cubit.selectMood(Mood.low);
    expect(cubit.state.entries, isEmpty);
    cubit.filter(LibraryFilter.locked);
    expect(cubit.state.entries, isEmpty);
    expect(cubit.state.folders.single.id, locked);
    await expectLater(folders.move(id, locked), throwsStateError);
    await expectLater(folders.move(privateId, folder), throwsStateError);
  });
  test(
    'moving and removing a folder preserves the entry and its pending draft',
    () async {
      final id = await journal.save(
        title: 'Original',
        body: '',
        color: NoteColor.yellow,
      );
      final draft = await journal.save(
        title: 'Draft',
        body: '',
        color: NoteColor.yellow,
        draft: true,
        draftOf: id,
      );
      final folder = await folders.create('Ideas', NoteColor.blue);
      await folders.move(id, folder);
      expect((await journal.get(id))!.collectionId, folder);
      expect((await journal.get(draft))!.collectionId, folder);
      await folders.delete(folder);
      expect((await journal.get(id))!.collectionId, isNull);
      expect((await journal.get(draft))!.collectionId, isNull);
    },
  );
}
