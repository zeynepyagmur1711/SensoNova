import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_log_provider.dart';
import 'package:sensonova_mobile/presentation/screens/safety/safety_support_screen.dart';

import '../mocks/in_memory_intervention_log_repository.dart';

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
    overrides: [
      interventionLogRepositoryProvider
          .overrideWithValue(InMemoryInterventionLogRepository()),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const SafetySupportScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('SafetySupportScreen', () {
    testWidgets('renders guidance and emergency button', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Safety Support'), findsWidgets);
      expect(find.text('I Need Help Right Now'), findsOneWidget);
    });

    testWidgets('tapping emergency button shows confirmation snackbar',
        (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('I Need Help Right Now'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
