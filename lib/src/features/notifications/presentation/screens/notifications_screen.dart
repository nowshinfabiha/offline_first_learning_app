import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_codebase/src/imports/core_imports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_codebase/src/features/notifications/presentation/providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final push = FirebaseNotificationService.instance;
    final colors = context.colors;
    final textTheme = context.textTheme;
    ref.listen(foregroundPushMessagesProvider, (previous, next) {
      if (next case AsyncData()) {
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadNotificationCountProvider);
      }
    });

    return Scaffold(
      appBar: const AppTopBar(title: 'Notifications'),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Push notifications', style: textTheme.titleMedium),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    push.isAvailable
                        ? 'Choose whether this device can receive learning updates.'
                        : 'Add the Firebase app settings in .env to enable push delivery.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Enable push notifications',
                    variant: ButtonVariant.secondary,
                    prefixIcon: const Icon(Icons.notifications_active_outlined),
                    onPressed: !push.isAvailable
                        ? null
                        : () async {
                            try {
                              final status =
                                  await push.requestPermissionAndRegister();
                              if (!context.mounted) return;
                              final allowed =
                                  status == AuthorizationStatus.authorized ||
                                      status == AuthorizationStatus.provisional;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(allowed
                                      ? 'Notifications enabled for this device.'
                                      : 'Notification permission was not granted.'),
                                ),
                              );
                            } catch (error) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Could not enable notifications: $error')),
                              );
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: Text('Inbox', style: textTheme.titleLarge)),
              TextButton(
                onPressed: () async {
                  await ref.read(notificationsServiceProvider).markAllRead();
                  ref.invalidate(notificationsProvider);
                  ref.invalidate(unreadNotificationCountProvider);
                },
                child: const Text('Mark all read'),
              ),
            ],
          ),
          notifications.when(
            loading: () => Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => AppErrorWidget(
              message: 'Could not load notifications.',
              onRetry: () => ref.invalidate(notificationsProvider),
            ),
            data: (items) => items.isEmpty
                ? const AppEmptyState(
                    title: 'You are all caught up',
                    subtitle: 'New learning updates will appear here.',
                  )
                : Column(
                    children: items.map((item) {
                      final readAt = item['readAt'];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            readAt == null
                                ? Icons.notifications_active_outlined
                                : Icons.notifications_none,
                          ),
                          title: Text(item['title']?.toString() ?? 'Update'),
                          subtitle: Text(item['body']?.toString() ?? ''),
                          isThreeLine: true,
                          onTap: readAt != null
                              ? null
                              : () async {
                                  await ref
                                      .read(notificationsServiceProvider)
                                      .markRead(item['id'] as String);
                                  ref.invalidate(notificationsProvider);
                                  ref.invalidate(
                                      unreadNotificationCountProvider);
                                },
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
