import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/goals_table.dart';

part 'goals_dao.g.dart';

@DriftAccessor(tables: [GoalsTable])
class GoalsDao extends DatabaseAccessor<AppDatabase> with _$GoalsDaoMixin {
  GoalsDao(AppDatabase db) : super(db);

  Future<List<GoalsTableData>> getAllGoals() => select(goalsTable).get();

  Stream<List<GoalsTableData>> watchGoals() => select(goalsTable).watch();

  Future<GoalsTableData?> getGoalById(String id) =>
      (select(goalsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertGoal(GoalsTableCompanion goal) =>
      into(goalsTable).insert(goal);

  Future<bool> updateGoal(GoalsTableCompanion goal) =>
      update(goalsTable).replace(goal);

  Future<int> deleteGoal(String id) =>
      (delete(goalsTable)..where((t) => t.id.equals(id))).go();

  Future<void> upsertGoals(List<GoalsTableData> goals) async {
    await batch((batch) {
      batch.insertAll(
        goalsTable,
        goals,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<GoalsTableData>> getPendingGoals() =>
      (select(goalsTable)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<void> clearCache() => delete(goalsTable).go();
}
