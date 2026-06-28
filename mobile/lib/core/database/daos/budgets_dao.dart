import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/budgets_table.dart';

part 'budgets_dao.g.dart';

@DriftAccessor(tables: [BudgetsTable])
class BudgetsDao extends DatabaseAccessor<AppDatabase> with _$BudgetsDaoMixin {
  BudgetsDao(AppDatabase db) : super(db);

  Future<List<BudgetsTableData>> getAllBudgets() => select(budgetsTable).get();

  Stream<List<BudgetsTableData>> watchBudgets() => select(budgetsTable).watch();

  Future<BudgetsTableData?> getBudgetById(String id) =>
      (select(budgetsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertBudget(BudgetsTableCompanion budget) =>
      into(budgetsTable).insert(budget);

  Future<bool> updateBudget(BudgetsTableCompanion budget) =>
      update(budgetsTable).replace(budget);

  Future<int> deleteBudget(String id) =>
      (delete(budgetsTable)..where((t) => t.id.equals(id))).go();

  Future<void> upsertBudgets(List<BudgetsTableData> budgets) async {
    await batch((batch) {
      batch.insertAll(
        budgetsTable,
        budgets,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<BudgetsTableData>> getPendingBudgets() =>
      (select(budgetsTable)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<void> clearCache() => delete(budgetsTable).go();
}
