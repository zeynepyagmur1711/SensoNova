import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/data/ble/fake_ble_service.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_log_provider.dart';
import 'package:sensonova_mobile/presentation/widgets/intervention/intervention_panel.dart';

import '../mocks/in_memory_intervention_log_repository.dart';

Widget _buildApp({BleConnectionState bleState = BleConnectionState.disconnected}) {
  final service = FakeBleService(deviceId: 'fake-device-001');
  return ProviderScope(
    overrides: [
      bleServiceProvider.overrideWithValue(service),
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(bleState),
      ),
      interventionLogRepositoryProvider
          .overrideWithValue(InMemoryInterventionLogRepository()),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: InterventionPanel()),
    ),
  );
}

void main() {
  group('InterventionPanel', () {
    testWidgets('renders pressure and vibration controls', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Manual Support'), findsOneWidget);
      expect(find.text('Pressure'), findsOneWidget);
      expect(find.text('Vibration'), findsOneWidget);
      expect(find.text('Send'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
    });

    testWidgets('send button exists and is initially disabled when disconnected',
        (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('toggling vibration shows mode selector', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(find.text('Continuous'), findsOneWidget);
      expect(find.text('Pulse'), findsOneWidget);
    });
  });
}
