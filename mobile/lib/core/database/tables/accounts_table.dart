import 'package:drift/drift.dart';

class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get accountName => text().named('account_name')();
  TextColumn get accountType => text().named('account_type')();
  RealColumn get balance => real().withDefault(const Constant(0))();
  TextColumn get color => text()();
  TextColumn get icon => text()();
  BoolColumn get isPrimary => boolean().named('is_primary').withDefault(const Constant(false))();
  TextColumn get syncStatus => text().named('sync_status').withDefault(const Constant('synced'))();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
