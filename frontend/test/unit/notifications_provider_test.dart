import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/domain/entities/notification_item.dart';
import 'package:sensonova_mobile/presentation/providers/notifications_provider.dart';

void main() {
  group('notificationListProvider', () {
    test('returns mock notifications', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifications = await container.read(notificationListProvider.future);
      expect(notifications.length, 5);
    });
  });

  group('filteredNotificationsProvider', () {
    test('unread filter excludes read items', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(notificationFilterProvider.notifier).state =
          NotificationFilter.unread;
      final filtered =
          await container.read(filteredNotificationsProvider.future);

      expect(filtered.every((n) => !n.isRead), isTrue);
    });

    test('important filter returns only high priority', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(notificationFilterProvider.notifier).state =
          NotificationFilter.important;
      final filtered =
          await container.read(filteredNotificationsProvider.future);

      expect(filtered.every((n) => n.priority == NotificationPriority.high), isTrue);
    });
  });

  group('unreadNotificationCountProvider', () {
    test('counts unread notifications', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final count = await container.read(unreadNotificationCountProvider.future);
      expect(count, greaterThan(0));
    });
  });
}
