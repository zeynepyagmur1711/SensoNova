/// A single message inside a conversation thread.
class MessageItem {
  const MessageItem({
    required this.id,
    required this.threadId,
    required this.senderName,
    required this.senderRole,
    required this.body,
    required this.sentAt,
    required this.isMine,
  });

  final String id;
  final String threadId;
  final String senderName;
  final String senderRole;
  final String body;
  final DateTime sentAt;
  final bool isMine;
}
