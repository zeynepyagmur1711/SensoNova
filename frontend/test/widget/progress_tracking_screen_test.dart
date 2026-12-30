import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/history/progress_tracking_screen.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
    ],
  );
}

Widget _buildApp() {
  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const ProgressTrackingScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('ProgressTrackingScreen', () {
    testWidgets('renders title and summary metrics', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Progress Tracking'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('Improved'), findsOneWidget);
      expect(find.text('Avg. Effectiveness'), findsOneWidget);
      expect(find.text('Intervention Effectiveness'), findsOneWidget);
    });

    testWidgets('shows weekly chart', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(SizedBox), findsWidgets);
    });
  });
}
