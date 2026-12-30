import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/data/ble/fake_ble_service.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_log_provider.dart';
import 'package:sensonova_mobile/presentation/screens/intervention/manual_support_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/intervention/intervention_panel.dart';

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
  final service = FakeBleService(deviceId: 'fake-device-001');
  return ProviderScope(
    overrides: [
      bleServiceProvider.overrideWithValue(service),
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(BleConnectionState.active),
      ),
      interventionLogRepositoryProvider
          .overrideWithValue(InMemoryInterventionLogRepository()),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const ManualSupportScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('ManualSupportScreen', () {
    testWidgets('renders title and intervention panel', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Manual Support'), findsWidgets);
      expect(find.byType(InterventionPanel), findsOneWidget);
      expect(find.text('Recent Commands'), findsOneWidget);
    });

    testWidgets('shows empty log message', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('No commands sent yet'), findsOneWidget);
    });
  });
}
