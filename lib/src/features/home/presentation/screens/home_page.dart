import 'package:flutter_codebase/src/imports/core_imports.dart';
import 'package:flutter_codebase/src/imports/packages_imports.dart';

import 'package:flutter_codebase/src/features/auth/presentation/providers/session_provider.dart';
import 'package:flutter_codebase/src/features/learning/presentation/providers/learning_provider.dart';
import 'package:flutter_codebase/src/features/notifications/presentation/providers/notifications_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(foregroundPushMessagesProvider, (previous, next) {
      if (next is AsyncData) {
        ref.invalidate(unreadNotificationCountProvider);
      }
    });
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final session = ref.watch(sessionProvider);
    final user = session.userOrNull;
    final courses = ref.watch(myCoursesProvider);
    final unreadCount =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppTopBar(
        title: 'home.home_title'.tr(),
        actions: [
          Badge(
            isLabelVisible: unreadCount > 0,
            label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
            child: AppIconButton(
              icon: Icons.notifications_outlined,
              tooltip: 'Notifications',
              onPressed: () => context.push(AppRoutes.notifications),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myCoursesProvider.future),
          child: ListView(
            padding: EdgeInsets.all(AppSpacing.xl),
            children: [
              Text(
                user?.name ?? user?.email ?? 'home.welcome_home'.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                'Your learning continues, even when the connection does not.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              Text('My courses', style: textTheme.titleLarge),
              SizedBox(height: AppSpacing.md),
              courses.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Courses are unavailable right now.'),
                    SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => ref.invalidate(myCoursesProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
                data: (items) => items.isEmpty
                    ? const Text('Your enrolled courses will appear here.')
                    : Column(
                        children: items.map((item) {
                          final course = Map<String, dynamic>.from(
                            item['course'] as Map,
                          );
                          final percent =
                              (item['percent'] as num?)?.toDouble() ?? 0;
                          return Card(
                            margin: EdgeInsets.only(bottom: AppSpacing.md),
                            child: Padding(
                              padding: EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    course['title']?.toString() ?? 'Course',
                                    style: textTheme.titleMedium,
                                  ),
                                  SizedBox(height: AppSpacing.sm),
                                  Text(
                                    course['instructorName']?.toString() ?? '',
                                    style: textTheme.bodySmall,
                                  ),
                                  SizedBox(height: AppSpacing.md),
                                  LinearProgressIndicator(
                                      value: (percent / 100).clamp(0, 1)),
                                  SizedBox(height: AppSpacing.xs),
                                  Text('${percent.round()}% complete'),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
