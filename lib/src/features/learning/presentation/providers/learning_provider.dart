import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_codebase/src/services/app_database_provider.dart';
import '../../data/repositories/learning_repository.dart';

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return LearningRepository(database: ref.watch(appDatabaseProvider));
});

final myCoursesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(learningRepositoryProvider).myCourses(),
);
