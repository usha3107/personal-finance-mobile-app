import 'package:drift/drift.dart';

class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get categoryId => text().named('category_id')();
  TextColumn get budgetName => text().named('budget_name')();
  RealColumn get amountLimit => real().named('amount_limit')();
  RealColumn get spentAmount => real().named('spent_amount').withDefault(const Constant(0))();
  TextColumn get periodType => text().named('period_type')();
  DateTimeColumn get startDate => dateTime().named('start_date')();
  DateTimeColumn get endDate => dateTime().named('end_date')();
  BoolColumn get isActive => boolean().named('is_active').withDefault(const Constant(true))();
  RealColumn get alertThreshold => real().named('alert_threshold').withDefault(const Constant(80))();
  TextColumn get syncStatus => text().named('sync_status').withDefault(const Constant('synced'))();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
