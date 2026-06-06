import 'package:drift/drift.dart';

class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get accountId => text().named('account_id')();
  TextColumn get categoryId => text().named('category_id')();
  RealColumn get amount => real()();
  TextColumn get transactionType => text().named('transaction_type')();
  TextColumn get description => text().nullable()();
  DateTimeColumn get transactionDate => dateTime().named('transaction_date')();
  BoolColumn get isRecurring => boolean().named('is_recurring').withDefault(const Constant(false))();
  TextColumn get recurrenceRule => text().named('recurrence_rule').nullable()();
  TextColumn get syncStatus => text().named('sync_status').withDefault(const Constant('synced'))();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
