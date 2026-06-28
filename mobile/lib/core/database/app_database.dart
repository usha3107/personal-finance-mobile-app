import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/transactions_table.dart';
import 'tables/accounts_table.dart';
import 'tables/categories_table.dart';
import 'tables/budgets_table.dart';
import 'tables/goals_table.dart';
import 'daos/transactions_dao.dart';
import 'daos/accounts_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/budgets_dao.dart';
import 'daos/goals_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [TransactionsTable, AccountsTable, CategoriesTable, BudgetsTable, GoalsTable],
  daos: [TransactionsDao, AccountsDao, CategoriesDao, BudgetsDao, GoalsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'fintrack.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
