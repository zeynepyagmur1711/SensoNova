import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/entities/message_thread.dart';
import 'package:sensonova_mobile/presentation/providers/messages_provider.dart';
import 'package:sensonova_mobile/presentation/screens/communication/messages_list_screen.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
    ],
  );
}

Widget _buildApp({List<MessageThread>? threads}) {
  return ProviderScope(
    overrides: [
      if (threads != null)
        messageThreadsProvider.overrideWith((ref) async => threads),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const MessagesListScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('MessagesListScreen', () {
    testWidgets('renders title and thread cards', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Messages'), findsOneWidget);
      expect(find.byType(Card), findsAtLeastNWidgets(1));
    });

    testWidgets('shows empty state when no threads', (tester) async {
      await tester.pumpWidget(_buildApp(threads: []));
      await tester.pumpAndSettle();

      expect(find.text('No messages yet'), findsOneWidget);
    });

    testWidgets('tapping a thread navigates to conversation', (tester) async {
      String? capturedId;
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const MessagesListScreen(),
          ),
          GoRoute(
            path: '/messages/:threadId',
            builder: (ctx, state) {
              capturedId = state.pathParameters['threadId'];
              return const Scaffold(body: Text('Conversation'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();

      expect(find.text('Conversation'), findsOneWidget);
      expect(capturedId, isNotNull);
    });
  });
}
