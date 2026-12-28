import 'dart:convert';
import 'package:drift/drift.dart';
import 'app_database.dart';
import '../config/app_config.dart';

/// Applies server deltas transactionally and submits queued offline mutations.
class OfflineSyncService {
  OfflineSyncService({required AppDatabase database}) : _database = database;
  final AppDatabase _database;

  Future<void> enqueue({
    required String mutationId,
    required String type,
    required Map<String, dynamic> data,
  }) =>
      _database.into(_database.pendingMutations).insertOnConflictUpdate(
            PendingMutationsCompanion.insert(
              mutationId: mutationId,
              type: type,
              payload: jsonEncode(data),
              createdAt: DateTime.now().toUtc(),
            ),
          );

  Future<void> pull() async {
    var cursor = await _database.readSyncCursor();
    var hasMore = true;
    while (hasMore) {
      final response = await AppConfig.dio.get<Map<String, dynamic>>(
        '/sync/pull',
        queryParameters: {if (cursor != null) 'cursor': cursor, 'limit': 200},
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      await _database.transaction(() async {
        for (final raw in data['changes'] as List<dynamic>) {
          final change = Map<String, dynamic>.from(raw as Map);
          final entity = change['entity'] as String;
          final id = change['id'] as String;
          if (change['op'] == 'delete') {
            await (_database.delete(_database.cachedRecords)
                  ..where((row) =>
                      row.entity.equals(entity) & row.recordId.equals(id)))
                .go();
          } else {
            final record = Map<String, dynamic>.from(change['record'] as Map);
            await _database.putRecord(
              entity: entity,
              id: id,
              record: record,
              revision: (record['rev'] as num?)?.toInt() ?? 0,
            );
          }
        }
        cursor = data['cursor'] as String;
        await _database.writeSyncCursor(cursor!);
      });
      hasMore = data['hasMore'] as bool;
    }
  }

  Future<void> push() async {
    final mutations = await _database.select(_database.pendingMutations).get();
    for (var start = 0; start < mutations.length; start += 100) {
      final batch = mutations.skip(start).take(100).toList();
      final response = await AppConfig.dio.post<Map<String, dynamic>>(
        '/sync/push',
        data: {
          'mutations': batch
              .map((mutation) => {
                    'mutationId': mutation.mutationId,
                    'type': mutation.type,
                    'data': jsonDecode(mutation.payload),
                  })
              .toList(),
        },
      );
      final results = response.data!['data']['results'] as List<dynamic>;
      await _database.transaction(() async {
        for (final raw in results) {
          final result = Map<String, dynamic>.from(raw as Map);
          final id = result['mutationId'] as String;
          final record = result['record'];
          if (record is Map) {
            final item = Map<String, dynamic>.from(record);
            final mutation =
                batch.firstWhere((entry) => entry.mutationId == id);
            final entity = mutation.type.split('.').first;
            final recordId = item['id']?.toString();
            if (entity.isNotEmpty && recordId != null) {
              await _database.putRecord(
                  entity: entity, id: recordId, record: item);
            }
          }
          // Rejected mutations need product-level recovery. Keep them queued for
          // inspection instead of silently discarding a student's work.
          if (result['status'] == 'applied' || result['status'] == 'conflict') {
            await (_database.delete(_database.pendingMutations)
                  ..where((row) => row.mutationId.equals(id)))
                .go();
          }
        }
      });
    }
  }

  Future<void> sync() async {
    await push();
    await pull();
  }
}
