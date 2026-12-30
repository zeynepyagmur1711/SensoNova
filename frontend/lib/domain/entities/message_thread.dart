/// A conversation thread summary shown in the messages list.
class MessageThread {
  const MessageThread({
    required this.id,
    required this.participantName,
    required this.participantRole,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.isEncrypted = true,
  });

  final String id;
  final String participantName;
  final String participantRole;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final bool isEncrypted;
}
