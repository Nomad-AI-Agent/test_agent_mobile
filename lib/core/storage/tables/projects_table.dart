import 'package:drift/drift.dart';

class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  IntColumn get runsCount => integer().withDefault(const Constant(0))();

  // Project creation date (API `created_at_iso`). The SQL column keeps its
  // original name so existing databases need no migration.
  DateTimeColumn get createdAt => dateTime().named('last_run_date')();
  TextColumn get userId => text().nullable()();

  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
