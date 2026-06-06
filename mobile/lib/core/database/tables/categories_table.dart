import 'package:drift/drift.dart';

class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get categoryName => text().named('category_name')();
  TextColumn get categoryType => text().named('category_type')();
  TextColumn get color => text()();
  TextColumn get icon => text()();
  BoolColumn get isDefault => boolean().named('is_default').withDefault(const Constant(false))();
  TextColumn get syncStatus => text().named('sync_status').withDefault(const Constant('synced'))();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
