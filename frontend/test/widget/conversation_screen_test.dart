import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/communication/conversation_screen.dart';

Widget _buildApp({required String threadId}) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ConversationScreen(threadId: threadId),
    ),
  );
}

void main() {
  group('ConversationScreen', () {
    testWidgets('renders messages for thread-1', (tester) async {
      await tester.pumpWidget(_buildApp(threadId: 'thread-1'));
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Merhaba, son verileri inceledim.'), findsOneWidget);
      expect(find.text('Type a message'), findsOneWidget);
    });

    testWidgets('sending a message adds it to the list', (tester) async {
      await tester.pumpWidget(_buildApp(threadId: 'thread-1'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(find.text('Test message'), findsOneWidget);
    });
  });
}
