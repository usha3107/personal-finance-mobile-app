import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/accounts_table.dart';

part 'accounts_dao.g.dart';

@DriftAccessor(tables: [AccountsTable])
class AccountsDao extends DatabaseAccessor<AppDatabase> with _$AccountsDaoMixin {
  AccountsDao(AppDatabase db) : super(db);

  Future<List<AccountsTableData>> getAllAccounts() => select(accountsTable).get();

  Stream<List<AccountsTableData>> watchAccounts() => select(accountsTable).watch();

  Future<AccountsTableData?> getAccountById(String id) =>
      (select(accountsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertAccount(AccountsTableCompanion account) =>
      into(accountsTable).insert(account);

  Future<bool> updateAccount(AccountsTableCompanion account) =>
      update(accountsTable).replace(account);

  Future<int> deleteAccount(String id) =>
      (delete(accountsTable)..where((t) => t.id.equals(id))).go();

  Future<void> upsertAccounts(List<AccountsTableData> accounts) async {
    await batch((batch) {
      batch.insertAll(
        accountsTable,
        accounts,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<AccountsTableData>> getPendingAccounts() =>
      (select(accountsTable)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<void> clearCache() => delete(accountsTable).go();
}
