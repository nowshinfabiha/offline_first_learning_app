import 'package:dio/dio.dart';
import 'package:flutter_codebase/src/config/app_config.dart';
import 'package:flutter_codebase/src/services/app_database.dart';

/// Reads and updates notification records through the LMS API, with a Drift
/// cache for the inbox when a student temporarily loses connectivity.
class NotificationsService {
  NotificationsService({required AppDatabase database, required this.userId})
      : _database = database;
  final AppDatabase _database;
  final String userId;
  String get _cacheEntity => 'notification:$userId';

  Future<List<Map<String, dynamic>>> list({bool unreadOnly = false}) async {
    final cached = userId.isEmpty
        ? <Map<String, dynamic>>[]
        : await _database.recordsFor(_cacheEntity);
    try {
      final response = await AppConfig.dio.get<Map<String, dynamic>>(
        '/notifications',
        queryParameters: {'page': 1, 'limit': 100, 'unread': '$unreadOnly'},
      );
      final records = (response.data!['data'] as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(growable: false);
      await _database.transaction(() async {
        for (final item in records) {
          if (userId.isNotEmpty) {
            await _database.putRecord(
              entity: _cacheEntity,
              id: item['id'] as String,
              record: item,
            );
          }
        }
      });
      return records;
    } on DioException {
      return unreadOnly
          ? cached.where((item) => item['readAt'] == null).toList()
          : cached;
    }
  }

  Future<int> unreadCount() async {
    try {
      final response = await AppConfig.dio.get<Map<String, dynamic>>(
        '/notifications/unread-count',
      );
      return ((response.data!['data'] as Map)['count'] as num).toInt();
    } on DioException {
      if (userId.isEmpty) return 0;
      final cached = await _database.recordsFor(_cacheEntity);
      return cached.where((item) => item['readAt'] == null).length;
    }
  }

  Future<void> markRead(String id) async {
    await AppConfig.dio.post<void>('/notifications/$id/read');
    if (userId.isEmpty) return;
    final current = await _database.recordsFor(_cacheEntity);
    final record = current.where((item) => item['id'] == id).firstOrNull;
    if (record != null) {
      await _database.putRecord(
        entity: _cacheEntity,
        id: id,
        record: {...record, 'readAt': DateTime.now().toUtc().toIso8601String()},
      );
    }
  }

  Future<void> markAllRead() async {
    await AppConfig.dio.post<void>('/notifications/read-all');
    if (userId.isEmpty) return;
    final current = await _database.recordsFor(_cacheEntity);
    final readAt = DateTime.now().toUtc().toIso8601String();
    await _database.transaction(() async {
      for (final record in current) {
        if (record['readAt'] == null) {
          await _database.putRecord(
            entity: _cacheEntity,
            id: record['id'] as String,
            record: {...record, 'readAt': readAt},
          );
        }
      }
    });
  }
}
