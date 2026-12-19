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
            noteColor: mood == Mood.okay ? NoteColor.blue : mood.color,
            aiReflection: offset == 0
                ? const Value(
                    "A few pages before breakfast gave you time to yourself.",
                  )
                : const Value.absent(),
            createdAt: date,
            updatedAt: date,
            collectionId: Value(folder),
          ),
        );
    await db
        .into(db.entryTags)
        .insert(EntryTagsCompanion.insert(entryId: id, tagId: tag));
  }

  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  for (final task in ['Walk 20 minutes', 'Call home', 'Plan the week']) {
    await db
        .into(db.planItems)
        .insert(
          PlanItemsCompanion.insert(description: task, forDate: tomorrow),
        );
  }
  await db
      .into(db.reflections)
      .insert(
        ReflectionsCompanion.insert(
          isoWeek: isoWeek(now),
          type: InsightType.pattern,
          headline: 'A pattern and one idea for next week.',
          body: 'Quiet mornings stood out.',
          action: 'Read before breakfast.',
        ),
      );
}
