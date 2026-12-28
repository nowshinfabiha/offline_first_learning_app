import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_codebase/src/services/app_database_provider.dart';
import 'package:flutter_codebase/src/services/firebase_notification_service.dart';
import 'package:flutter_codebase/src/services/notifications_service.dart';
import 'package:flutter_codebase/src/features/auth/presentation/providers/session_provider.dart';

final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  final userId = ref.watch(sessionProvider).userOrNull?.id ?? '';
  return NotificationsService(
    database: ref.watch(appDatabaseProvider),
    userId: userId,
  );
});

final notificationsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.watch(notificationsServiceProvider).list();
});

final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((ref) {
  return ref.watch(notificationsServiceProvider).unreadCount();
});

final foregroundPushMessagesProvider = StreamProvider.autoDispose((ref) {
  return FirebaseNotificationService.instance.foregroundMessages;
});

final openedPushMessagesProvider = StreamProvider.autoDispose((ref) {
  return FirebaseNotificationService.instance.openedMessages;
});
