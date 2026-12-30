enum NotificationPriority { high, updates, info }

/// An in-app notification item.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.priority,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String title;
  final String body;
  final NotificationPriority priority;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;
}
