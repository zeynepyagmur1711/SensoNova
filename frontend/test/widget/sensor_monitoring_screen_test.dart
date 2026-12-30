import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/screens/sensors/sensor_monitoring_screen.dart';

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
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(BleConnectionState.active),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const SensorMonitoringScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('SensorMonitoringScreen', () {
    testWidgets('renders title and sensor cards', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Sensor Monitoring'), findsOneWidget);
      expect(find.text('EMG'), findsWidgets);
      expect(find.text('Heart Rate'), findsWidgets);
    });
  });
}
