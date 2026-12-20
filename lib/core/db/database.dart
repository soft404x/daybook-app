import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:path_provider/path_provider.dart';

import '../../shared/models/note.dart';

import '../utils/iso_week.dart';

part 'database.g.dart';
part 'demo.dart';

enum InsightType { pattern, win, idea }

enum InsightStatus { pending, skipped, accepted }

class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withLength(min: 1).collate(Collate.noCase).unique()();
  TextColumn get color => textEnum<NoteColor>()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
}

class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get mood => textEnum<Mood>().nullable()();
  TextColumn get noteColor => textEnum<NoteColor>()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  IntColumn get collectionId => integer().nullable().references(
    Collections,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get aiReflection => text().nullable()();
  IntColumn get draftOf => integer().nullable().references(
    Entries,
    #id,
    onDelete: KeyAction.cascade,
  )();
  BoolColumn get draft => boolean().withDefault(const Constant(false))();
}

class EntryPhotos extends Table {
  IntColumn get entryId =>
      integer().references(Entries, #id, onDelete: KeyAction.cascade)();
  BlobColumn get bytes => blob()();
  @override
  Set<Column> get primaryKey => {entryId};
}

class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withLength(min: 1).collate(Collate.noCase).unique()();
}

class EntryTags extends Table {
  IntColumn get entryId =>
      integer().references(Entries, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(Tags, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column> get primaryKey => {entryId, tagId};
}

class PlanItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get description => text().named("text").withLength(min: 1)();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  DateTimeColumn get forDate => dateTime()();
  IntColumn get sourceEntryId => integer().nullable().references(
    Entries,
    #id,
    onDelete: KeyAction.cascade,
  )();
}

class Reflections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get isoWeek => text()();
  TextColumn get type => textEnum<InsightType>()();
  TextColumn get headline => text()();
  TextColumn get body => text()();
  TextColumn get action => text()();
  TextColumn get status => textEnum<InsightStatus>().withDefault(
    Constant(InsightStatus.pending.name),
  )();
}

@DriftDatabase(
  tables: [
    Collections,
    Entries,
    EntryPhotos,
    Tags,
    EntryTags,
    PlanItems,
    Reflections,
  ],
)
class DaybookDatabase extends _$DaybookDatabase {
  DaybookDatabase(super.executor) : _demo = false;
  DaybookDatabase._preview() : _demo = true, super(NativeDatabase.memory());
  final bool _demo;
  factory DaybookDatabase.open() {
    if (kDebugMode && const bool.fromEnvironment('DAYBOOK_DEMO')) {
      return DaybookDatabase._preview();
    }
    return DaybookDatabase(
      LazyDatabase(() async {
        final directory = await getApplicationSupportDirectory();
        return NativeDatabase.createInBackground(
          File.fromUri(directory.uri.resolve('daybook.sqlite')),
        );
      }),
    );
  }

  @override
  int get schemaVersion => 2;
  Future<void> _draftIndex() => customStatement(
    'CREATE UNIQUE INDEX one_edit_per_entry ON entries(draft_of)',
  );
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _draftIndex();
      await customStatement(
        'CREATE INDEX entries_timeline ON entries(draft, created_at DESC)',
      );
      await customStatement(
        'CREATE INDEX plans_by_date ON plan_items(for_date)',
      );
      await customStatement(
        'CREATE INDEX reflections_by_week ON reflections(iso_week)',
      );
    },
    onUpgrade: (m, from, to) async {
      if (from == 1 && to == 2) {
        await transaction(() async {
          await m.addColumn(entries, entries.draftOf);
          await m.createTable(entryPhotos);
          await _draftIndex();
        });
        return;
      }
      throw StateError('Unsupported Daybook schema transition $from to $to');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
      if (kDebugMode && _demo && details.wasCreated) {
        await _seedDemo(this, DateTime.now());
      }
    },
  );
}
