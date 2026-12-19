part of 'database.dart';

Future<void> _seedDemo(DaybookDatabase db, DateTime now) async {
  final folder = await db
      .into(db.collections)
      .insert(
        CollectionsCompanion.insert(name: 'Small joys', color: NoteColor.mint),
      );
  final tag = await db
      .into(db.tags)
      .insert(TagsCompanion.insert(name: 'gratitude'));
  final samples = [
    (
      'A quiet morning',
      'I made tea and read a few pages before breakfast.',
      Mood.good,
    ),
    (
      'A little sunshine',
      'The rain cleared just in time for a walk.',
      Mood.great,
    ),
    ('Reading list', 'I picked a new book for the weekend.', Mood.okay),
  ];
  for (final (offset, (title, body, mood)) in samples.indexed) {
    final date = DateTime(
      now.year,
      now.month,
      now.day - offset,
      now.hour,
      now.minute,
    );
    final id = await db
        .into(db.entries)
        .insert(
          EntriesCompanion.insert(
            title: title,
            body: body,
            mood: Value(mood),
            noteColor: mood.color,
            createdAt: date,
            updatedAt: date,
            collectionId: Value(folder),
          ),
        );
    await db
        .into(db.entryTags)
        .insert(EntryTagsCompanion.insert(entryId: id, tagId: tag));
  }
}
