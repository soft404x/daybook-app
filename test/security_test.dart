import 'package:daybook/features/settings/data/journal_pdf.dart';

import 'dart:convert';
import 'dart:math';

import 'package:daybook/core/db/database.dart';
import 'package:daybook/core/security/protection.dart';
import 'package:daybook/core/security/vault.dart';
import 'package:daybook/features/collections/data/collection_repository.dart';
import 'package:daybook/features/journal/data/journal_repository.dart';
import 'package:daybook/features/settings/data/backups.dart';
import 'package:daybook/shared/models/note.dart';
import 'package:drift/drift.dart' show Value, Uint8List;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

String pin() => Random.secure().nextInt(10000).toString().padLeft(4, '0');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DaybookDatabase db;
  late JournalRepository journal;
  late Protection security;
  late Vault vault;
  late Backups backups;
  setUp(() {
    db = DaybookDatabase(NativeDatabase.memory());
    journal = JournalRepository(db);
    security = Protection(EphemeralStore());
    vault = Vault(db, security);
    backups = Backups(db, security);
  });
  tearDown(() => db.close());
  test('PIN verifier persists and rejects incorrect input', () async {
    final code = pin();
    await security.setPin(code);
    final reopened = Protection(security.store);
    expect(await reopened.verify(code), isTrue);
    expect(
      await reopened.verify(code.split('').map((c) => 9 - int.parse(c)).join()),
      isFalse,
    );
    await security.erase();
    expect(await reopened.configured, isFalse);
  });
  test('locking an entry also protects edits, tags and photos', () async {
    final id = await journal.save(
      title: 'Sample',
      body: 'Example',
      color: NoteColor.blue,
      tags: ['demo'],
      photo: Value(Uint8List.fromList([1, 2])),
    );
    await journal.save(
      title: 'Edit',
      body: 'Draft',
      color: NoteColor.blue,
      draft: true,
      draftOf: id,
    );
    await vault.setEntry(id, true);
    expect(await journal.get(id), isNull);
    expect(await db.select(db.tags).get(), isEmpty);
    expect(await db.select(db.entryPhotos).get(), isEmpty);
    final rows = await db.select(db.entries).get();
    expect(
      rows.every(
        (e) =>
            e.isLocked &&
            e.title.isEmpty &&
            !['Example', 'Draft'].contains(e.body),
      ),
      isTrue,
    );
    final key = await security.envelope();
    await expectLater(key.open(rows.first.body, 'entry/0'), throwsA(anything));
    await vault.setEntry(id, false);
    expect((await journal.get(id))!.body, 'Example');
    expect(await journal.tagsFor(id), ['demo']);
    expect((await db.select(db.entryPhotos).getSingle()).bytes, [1, 2]);
  });
  test(
    'encrypted backup migrates nested locks to a fresh device key',
    () async {
      final folder = await CollectionRepository(db)
          .create('Folder', NoteColor.blue);
      final id = await journal.save(
        title: 'Sample',
        body: 'Example',
        color: NoteColor.blue,
        collectionId: folder,
        lockWith: vault,
      );
      await journal.save(
        title: 'Other',
        body: 'Second',
        color: NoteColor.blue,
        collectionId: folder,
      );
      await vault.setFolder(folder, true);
      expect(await journal.published(), isEmpty);
      await expectLater(backups.export(), throwsStateError);
      final pass = base64Encode(randomSalt());
      final archive = backups.parse(await backups.export(password: pass));
      await backups.erase();
      await security.erase();
      await security.setPin(pin());
      await expectLater(
        backups.restore(archive, password: base64Encode(randomSalt())),
        throwsA(anything),
      );
      await backups.restore(archive, password: pass);
      expect(await vault.folderName(folder), 'Folder');
      expect(await vault.readLocked(folder: folder), hasLength(2));
      await vault.setFolder(folder, false);
      expect((await journal.published()).single.title, 'Other');
      expect(await journal.get(id), isNull);
      await vault.setEntry(id, false);
      expect((await journal.get(id))!.title, 'Sample');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
  test('invalid photo rolls back replacement', () async {
    final id = await journal.save(
      title: 'Example',
      body: 'Example',
      color: NoteColor.blue,
    );
    final data = backups.parse(await backups.export());
    (data['entries'] as List).single['title'] = 'Changed';
    data['photos'] = [
      {'id': id, 'image': '!'},
    ];
    await expectLater(backups.restore(data), throwsFormatException);
    expect((await journal.get(id))!.title, 'Example');
  });
  test('PDF only exports published public entries', () async {
    await journal.save(
      title: 'Draft',
      body: 'Sample',
      color: NoteColor.blue,
      draft: true,
    );
    await journal.save(
      title: 'Locked',
      body: 'Sample',
      color: NoteColor.blue,
      lockWith: vault,
    );
    await expectLater(journalPdf(journal, 'en'), throwsStateError);
    await journal.save(title: 'Public', body: 'Sample', color: NoteColor.blue);
    final bytes = await journalPdf(journal, 'en');
    expect(ascii.decode(bytes.take(4).toList()), '%PDF');
  });
}
