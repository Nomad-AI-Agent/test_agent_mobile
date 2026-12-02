import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:test_agent_mobile/core/storage/daos/projects_dao.dart';
import 'package:test_agent_mobile/core/storage/daos/runs_dao.dart';
import 'package:test_agent_mobile/core/storage/tables/run_steps_table.dart';

import 'package:test_agent_mobile/core/storage/tables/projects_table.dart';
import 'package:test_agent_mobile/core/storage/tables/runs_table.dart';
import 'package:test_agent_mobile/core/storage/tables/run_targets_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Projects, Runs, RunTargets, RunSteps],
  daos: [ProjectsDao, RunsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // Bump this and add a MigrationStrategy step whenever you change a
  // table's shape after the app has shipped.
  @override
  int get schemaVersion => 1;

  /// Deletes every cached row (all tables hold the signed-in user's data).
  Future<void> clearUserData() => transaction(() async {
    await delete(runSteps).go();
    await delete(runTargets).go();
    await delete(runs).go();
    await delete(projects).go();
  });

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      // SQLite doesn't enforce foreign keys by default — this makes
      // the cascade deletes we declared in the tables actually work.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
