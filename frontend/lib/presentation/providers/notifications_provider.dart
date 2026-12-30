import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/notification_item.dart';

/// Filter for the notification list.
enum NotificationFilter { all, unread, important, updates, info }

final notificationFilterProvider = StateProvider<NotificationFilter>(
  (ref) => NotificationFilter.all,
);

/// Mock notification list — real endpoint in M5 milestone.
final notificationListProvider =
    FutureProvider<List<NotificationItem>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 200));
  final now = DateTime.now();
  return [
    NotificationItem(
      id: 'n-1',
      title: 'Yüksek aktivasyon algılandı',
      body: 'Cihaz yüksek aktivasyon örüntüsü bildirdi.',
      priority: NotificationPriority.high,
      createdAt: now.subtract(const Duration(minutes: 10)),
    ),
    NotificationItem(
      id: 'n-2',
      title: 'Günlük özet hazır',
      body: 'Dünkü regülasyon özetinize göz atın.',
      priority: NotificationPriority.info,
      createdAt: now.subtract(const Duration(hours: 3)),
      readAt: now.subtract(const Duration(hours: 2)),
    ),
    NotificationItem(
      id: 'n-3',
      title: 'Yeni randevu planlandı',
      body: '16 Haziran saat 14:00 için randevu eklendi.',
      priority: NotificationPriority.updates,
      createdAt: now.subtract(const Duration(hours: 5)),
    ),
    NotificationItem(
      id: 'n-4',
      title: 'Cihaz bağlantısı kesildi',
      body: 'Bileklik bağlantısı bir süre kesildi.',
      priority: NotificationPriority.high,
      createdAt: now.subtract(const Duration(hours: 8)),
      readAt: now.subtract(const Duration(hours: 7)),
    ),
    NotificationItem(
      id: 'n-5',
      title: 'Haftalık rapor güncellendi',
      body: 'İlerleme raporunuz hazır.',
      priority: NotificationPriority.info,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ];
});

/// Filtered view of [notificationListProvider].
final filteredNotificationsProvider =
    FutureProvider<List<NotificationItem>>((ref) async {
  final all = await ref.watch(notificationListProvider.future);
  final filter = ref.watch(notificationFilterProvider);

  switch (filter) {
    case NotificationFilter.all:
      return all;
    case NotificationFilter.unread:
      return all.where((n) => !n.isRead).toList();
    case NotificationFilter.important:
      return all.where((n) => n.priority == NotificationPriority.high).toList();
    case NotificationFilter.updates:
      return all.where((n) => n.priority == NotificationPriority.updates).toList();
    case NotificationFilter.info:
      return all.where((n) => n.priority == NotificationPriority.info).toList();
  }
});

/// Total count of unread notifications (for badges).
final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final all = await ref.watch(notificationListProvider.future);
  return all.where((n) => !n.isRead).length;
});
