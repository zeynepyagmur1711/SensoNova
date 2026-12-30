import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/message_item.dart';
import '../../domain/entities/message_thread.dart';

/// Mock message threads — real endpoint in M5 milestone.
final messageThreadsProvider = FutureProvider<List<MessageThread>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 200));
  final now = DateTime.now();
  return [
    MessageThread(
      id: 'thread-1',
      participantName: 'Dr. Ayşe Yılmaz',
      participantRole: 'therapist',
      lastMessage: 'Bugünkü seans notlarını paylaştım.',
      lastMessageAt: now.subtract(const Duration(minutes: 15)),
      unreadCount: 2,
      isEncrypted: true,
    ),
    MessageThread(
      id: 'thread-2',
      participantName: 'Mehmet Demir',
      participantRole: 'caregiver',
      lastMessage: 'Bilekliği takarken dikkat edelim.',
      lastMessageAt: now.subtract(const Duration(hours: 2)),
      unreadCount: 0,
      isEncrypted: true,
    ),
    MessageThread(
      id: 'thread-3',
      participantName: 'Sena Kaya',
      participantRole: 'therapist',
      lastMessage: 'Yarınki randevuyu hatırlatalım.',
      lastMessageAt: now.subtract(const Duration(hours: 5)),
      unreadCount: 1,
      isEncrypted: true,
    ),
  ];
});

/// Mock conversation messages for a given thread id.
final conversationProvider =
    FutureProvider.family<List<MessageItem>, String>((ref, threadId) async {
  await Future.delayed(const Duration(milliseconds: 200));
  final now = DateTime.now();
  return _mockMessagesForThread(threadId, now);
});

List<MessageItem> _mockMessagesForThread(String threadId, DateTime now) {
  switch (threadId) {
    case 'thread-1':
      return [
        MessageItem(
          id: 'm-1',
          threadId: threadId,
          senderName: 'Dr. Ayşe Yılmaz',
          senderRole: 'therapist',
          body: 'Merhaba, son verileri inceledim.',
          sentAt: now.subtract(const Duration(hours: 2)),
          isMine: false,
        ),
        MessageItem(
          id: 'm-2',
          threadId: threadId,
          senderName: 'Siz',
          senderRole: 'patient',
          body: 'Teşekkürler, hangi konularda destek gerekli?',
          sentAt: now.subtract(const Duration(hours: 1, minutes: 50)),
          isMine: true,
        ),
        MessageItem(
          id: 'm-3',
          threadId: threadId,
          senderName: 'Dr. Ayşe Yılmaz',
          senderRole: 'therapist',
          body: 'Bugünkü seans notlarını paylaştım.',
          sentAt: now.subtract(const Duration(minutes: 15)),
          isMine: false,
        ),
      ];
    case 'thread-2':
      return [
        MessageItem(
          id: 'm-4',
          threadId: threadId,
          senderName: 'Mehmet Demir',
          senderRole: 'caregiver',
          body: 'Bilekliği takarken dikkat edelim.',
          sentAt: now.subtract(const Duration(hours: 2)),
          isMine: false,
        ),
      ];
    case 'thread-3':
      return [
        MessageItem(
          id: 'm-5',
          threadId: threadId,
          senderName: 'Sena Kaya',
          senderRole: 'therapist',
          body: 'Yarınki randevuyu hatırlatalım.',
          sentAt: now.subtract(const Duration(hours: 5)),
          isMine: false,
        ),
      ];
    default:
      return [];
  }
}
