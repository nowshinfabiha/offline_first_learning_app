import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// JSON-backed cache keeps API records flexible while Drift provides durable,
/// transactional storage and indexed entity lookups.
class CachedRecords extends Table {
  TextColumn get entity => text()();
  TextColumn get recordId => text()();
  TextColumn get payload => text()();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entity, recordId};
}

class PendingMutations extends Table {
  TextColumn get mutationId => text()();
  TextColumn get type => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {mutationId};
}

class SyncMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [CachedRecords, PendingMutations, SyncMetadata])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'learning_cache'));

  @override
  int get schemaVersion => 1;

  Future<List<Map<String, dynamic>>> recordsFor(String entity) async {
    final rows = await (select(cachedRecords)
          ..where((row) => row.entity.equals(entity))
          ..orderBy([(row) => OrderingTerm.asc(row.recordId)]))
        .get();
    return rows
        .map((row) => Map<String, dynamic>.from(
              jsonDecode(row.payload) as Map,
            ))
        .toList(growable: false);
  }

  Future<void> putRecord({
    required String entity,
    required String id,
    required Map<String, dynamic> record,
    int revision = 0,
  }) =>
      into(cachedRecords).insertOnConflictUpdate(
        CachedRecordsCompanion.insert(
          entity: entity,
          recordId: id,
          payload: jsonEncode(record),
          revision: Value(revision),
          updatedAt: DateTime.now().toUtc(),
        ),
      );

  Future<String?> readSyncCursor() async {
    final row = await (select(syncMetadata)
          ..where((item) => item.key.equals('pull_cursor')))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSyncCursor(String cursor) =>
      into(syncMetadata).insertOnConflictUpdate(
        SyncMetadataCompanion.insert(key: 'pull_cursor', value: cursor),
      );
}
