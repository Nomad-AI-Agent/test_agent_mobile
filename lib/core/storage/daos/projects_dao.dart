import 'package:drift/drift.dart';

import 'package:test_agent_mobile/core/storage/app_database.dart';
import 'package:test_agent_mobile/core/storage/tables/projects_table.dart';

part 'projects_dao.g.dart';

@DriftAccessor(tables: [Projects])
class ProjectsDao extends DatabaseAccessor<AppDatabase>
    with _$ProjectsDaoMixin {
  ProjectsDao(super.db);

  Future<List<Project>> getAll() {
    return (select(
      projects,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
  }

  /// Upsert (insert or replace) — used when refreshing the cache from
  /// the API response.
  Future<void> upsertAll(List<ProjectsCompanion> rows) async {
    await batch((b) {
      b.insertAll(projects, rows, mode: InsertMode.insertOrReplace);
    });
  }
}
