import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/presentation/providers/messages_provider.dart';

void main() {
  group('messageThreadsProvider', () {
    test('returns mock threads', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final threads = await container.read(messageThreadsProvider.future);
      expect(threads.length, 3);
      expect(threads.first.participantName, isNotEmpty);
    });
  });

  group('conversationProvider', () {
    test('returns messages for known thread', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final messages = await container.read(conversationProvider('thread-1').future);
      expect(messages.length, 3);
      expect(messages.every((m) => m.threadId == 'thread-1'), isTrue);
    });

    test('returns empty list for unknown thread', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final messages = await container.read(conversationProvider('unknown').future);
      expect(messages, isEmpty);
    });
  });
}
