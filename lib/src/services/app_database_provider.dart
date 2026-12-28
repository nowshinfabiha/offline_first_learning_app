import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_database.dart';
import 'offline_sync_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  return OfflineSyncService(database: ref.watch(appDatabaseProvider));
});
