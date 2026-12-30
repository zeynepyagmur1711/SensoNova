import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/entities/notification_item.dart';
import 'package:sensonova_mobile/presentation/providers/notifications_provider.dart';
import 'package:sensonova_mobile/presentation/screens/communication/notifications_screen.dart';

Widget _buildApp({List<NotificationItem>? notifications}) {
  return ProviderScope(
    overrides: [
      if (notifications != null)
        notificationListProvider.overrideWith((ref) async => notifications),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const NotificationsScreen(),
    ),
  );
}

void main() {
  group('NotificationsScreen', () {
    testWidgets('renders title and filter chips', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread'), findsOneWidget);
      expect(find.text('Important'), findsOneWidget);
    });

    testWidgets('shows notification cards', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsAtLeastNWidgets(1));
    });

    testWidgets('shows empty state when no notifications', (tester) async {
      await tester.pumpWidget(_buildApp(notifications: []));
      await tester.pumpAndSettle();

      expect(find.text('No notifications'), findsOneWidget);
    });
  });
}
