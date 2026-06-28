import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/transactions_table.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [TransactionsTable])
class TransactionsDao extends DatabaseAccessor<AppDatabase> with _$TransactionsDaoMixin {
  TransactionsDao(AppDatabase db) : super(db);

  Future<List<TransactionsTableData>> getAllTransactions() => select(transactionsTable).get();

  Stream<List<TransactionsTableData>> watchTransactions() => select(transactionsTable).watch();

  Future<TransactionsTableData?> getTransactionById(String id) =>
      (select(transactionsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertTransaction(TransactionsTableCompanion transaction) =>
      into(transactionsTable).insert(transaction);

  Future<bool> updateTransaction(TransactionsTableCompanion transaction) =>
      update(transactionsTable).replace(transaction);

  Future<int> deleteTransaction(String id) =>
      (delete(transactionsTable)..where((t) => t.id.equals(id))).go();

  Future<void> upsertTransactions(List<TransactionsTableData> transactions) async {
    await batch((batch) {
      batch.insertAll(
        transactionsTable,
        transactions,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<TransactionsTableData>> getPendingTransactions() =>
      (select(transactionsTable)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<void> clearCache() => delete(transactionsTable).go();
}
