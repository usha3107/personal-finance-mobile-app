import 'package:drift/drift.dart';

class GoalsTable extends Table {
  @override
  String get tableName => 'goals';

  TextColumn get id => text()();
  TextColumn get userId => text().named('user_id')();
  TextColumn get goalName => text().named('goal_name')();
  RealColumn get targetAmount => real().named('target_amount')();
  RealColumn get savedAmount => real().named('saved_amount').withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime().named('target_date')();
  TextColumn get goalColor => text().named('goal_color')();
  TextColumn get goalIcon => text().named('goal_icon')();
  BoolColumn get isCompleted => boolean().named('is_completed').withDefault(const Constant(false))();
  TextColumn get syncStatus => text().named('sync_status').withDefault(const Constant('synced'))();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at').withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
