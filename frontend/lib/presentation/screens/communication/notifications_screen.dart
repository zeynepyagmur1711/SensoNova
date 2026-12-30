import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/notification_item.dart';
import '../../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notificationsAsync = ref.watch(filteredNotificationsProvider);
    final selectedFilter = ref.watch(notificationFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.notifications_title),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: POST /api/notifications/mark-read when backend ready.
              ref.invalidate(notificationListProvider);
            },
            child: Text(l10n.notifications_markAllRead),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _FilterChips(selected: selectedFilter),
            Expanded(
              child: notificationsAsync.when(
                data: (notifications) => notifications.isEmpty
                    ? _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length,
                        itemBuilder: (_, index) => _NotificationCard(
                          notification: notifications[index],
                        ),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: Text(
                    l10n.notifications_loadError,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends ConsumerWidget {
  const _FilterChips({required this.selected});
  final NotificationFilter selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filters = <(NotificationFilter, String)>[
      (NotificationFilter.all, l10n.notifications_all),
      (NotificationFilter.unread, l10n.notifications_unread),
      (NotificationFilter.important, l10n.notifications_important),
      (NotificationFilter.updates, l10n.notifications_updates),
      (NotificationFilter.info, l10n.notifications_info),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: filters.map((item) {
          final (filter, label) = item;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: selected == filter,
              onSelected: (_) => ref
                  .read(notificationFilterProvider.notifier)
                  .state = filter,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});
  final NotificationItem notification;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: _PriorityIcon(priority: notification.priority),
        title: Text(
          notification.title,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight:
                notification.isRead ? FontWeight.w400 : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.body,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.createdAt),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.info,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}.${local.month.toString().padLeft(2, '0')}.${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

class _PriorityIcon extends StatelessWidget {
  const _PriorityIcon({required this.priority});
  final NotificationPriority priority;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (priority) {
      NotificationPriority.high => (Icons.priority_high, AppColors.error),
      NotificationPriority.updates => (Icons.update, AppColors.info),
      NotificationPriority.info => (Icons.info_outline, AppColors.textSecondary),
    };
    return Icon(icon, color: color);
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 64,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.notifications_empty,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
