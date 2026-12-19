import 'package:drift/drift.dart';

import '../../../core/db/database.dart';

class ReflectionRepository {
  ReflectionRepository(this.db);
  final DaybookDatabase db;
  Stream<List<Reflection>> week(String isoWeek) =>
      (db.select(db.reflections)
            ..where((r) => r.isoWeek.equals(isoWeek))
            ..orderBy([(r) => OrderingTerm.asc(r.id)]))
          .watch();
  Future<int> add({
    required String isoWeek,
    required InsightType type,
    required String headline,
    required String body,
    required String action,
  }) => db
      .into(db.reflections)
      .insert(
        ReflectionsCompanion.insert(
          isoWeek: isoWeek,
          type: type,
          headline: headline,
          body: body,
          action: action,
        ),
      );
  Future<int> setStatus(int id, InsightStatus status) =>
      (db.update(db.reflections)..where((r) => r.id.equals(id))).write(
        ReflectionsCompanion(status: Value(status)),
      );

  Stream<List<PlanItem>> plan(DateTime date) {
    final local = date.toLocal();
    final start = DateTime(local.year, local.month, local.day);
    final end = DateTime(local.year, local.month, local.day + 1);
    return (db.select(db.planItems)
          ..where(
            (p) =>
                p.forDate.isBiggerOrEqualValue(start) &
                p.forDate.isSmallerThanValue(end),
          )
          ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .watch();
  }

  Future<int> addPlan(
    String description,
    DateTime date, {
    int? sourceEntryId,
  }) => db
      .into(db.planItems)
      .insert(
        PlanItemsCompanion.insert(
          description: description.trim(),
          forDate: date,
          sourceEntryId: Value(sourceEntryId),
        ),
      );
  Future<int> check(int id, bool done) =>
      (db.update(db.planItems)..where((p) => p.id.equals(id))).write(
        PlanItemsCompanion(done: Value(done)),
      );
  Future<int> removePlan(int id) =>
      (db.delete(db.planItems)..where((p) => p.id.equals(id))).go();
}
