import 'package:dio/dio.dart';
import 'package:flutter_codebase/src/config/app_config.dart';
import 'package:flutter_codebase/src/services/app_database.dart';

/// Loads a student's enrolled courses from the API and keeps the last good
/// response in Drift so the home screen remains useful without connectivity.
class LearningRepository {
  LearningRepository({required AppDatabase database}) : _database = database;
  final AppDatabase _database;

  Future<List<Map<String, dynamic>>> myCourses() async {
    final cached = await _database.recordsFor('my_course');
    try {
      final response = await AppConfig.dio.get<Map<String, dynamic>>(
        '/me/courses',
        queryParameters: const {'page': 1, 'limit': 100},
      );
      final items = (response.data!['data'] as List<dynamic>)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(growable: false);
      await _database.transaction(() async {
        for (final item in items) {
          final course = Map<String, dynamic>.from(item['course'] as Map);
          final id = course['id'] as String;
          await _database.putRecord(
            entity: 'my_course',
            id: id,
            record: {...item, 'id': id},
            revision: (course['rev'] as num?)?.toInt() ?? 0,
          );
        }
      });
      return items;
    } on DioException {
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }
}
