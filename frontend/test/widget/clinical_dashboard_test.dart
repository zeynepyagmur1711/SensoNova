import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/dashboard/clinical_dashboard_screen.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/sensor_provider.dart' show sensorStreamProvider, sensorBufferProvider, regulationStateProvider, latestSensorReadingProvider, SensorBufferNotifier;
import 'package:sensonova_mobile/presentation/providers/haptic_provider.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_history_provider.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/domain/entities/regulation_state.dart';
import 'package:sensonova_mobile/domain/entities/sensor_reading.dart';
import 'package:sensonova_mobile/domain/entities/intervention_event.dart';

class _StubBufferNotifier extends SensorBufferNotifier {
  _StubBufferNotifier(this._initial);
  final List<SensorReading> _initial;
  @override
  List<SensorReading> build() => _initial;
}

SensorReading _mockReading({double stressScore = 0.15}) => SensorReading(
      ts: DateTime.now(),
      emgRms: 28.5,
      gsrScl: 4.2,
      gsrScrPeaks: 0,
      hr: 72,
      hrvRmssd: 35.0,
      hrvSdnn: 40.0,
      temp: 36.5,
      imuActivity: 0.2,
      stressScore: stressScore,
      battery: 85,
      deviceId: 'test-device',
    );

Widget _buildDashboard({
  BleConnectionState bleState = BleConnectionState.active,
  RegulationState regulationState = RegulationState.stable,
  SensorReading? reading,
  List<InterventionEvent> history = const [],
}) {
  final r = reading ?? _mockReading();
  return ProviderScope(
    overrides: [
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(bleState),
      ),
      sensorStreamProvider.overrideWith(
        (ref) => Stream.value(r),
      ),
      regulationStateProvider.overrideWithValue(regulationState),
      latestSensorReadingProvider.overrideWithValue(r),
      sensorBufferProvider.overrideWith(() => _StubBufferNotifier([r])),
      isHapticActiveProvider.overrideWithValue(false),
      interventionHistoryProvider.overrideWith((_) async => history),
    ],
    child: MaterialApp(
      // TR locale — all existing string assertions are in Turkish.
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ClinicalDashboardScreen(),
    ),
  );
}

void main() {
  group('ClinicalDashboardScreen — B2', () {
    testWidgets('renders without crash when BLE active', (tester) async {
      await tester.pumpWidget(_buildDashboard());
      await tester.pump();

      expect(find.byType(ClinicalDashboardScreen), findsOneWidget);
    });

    testWidgets('shows Düzenli state label when stable', (tester) async {
      await tester.pumpWidget(_buildDashboard(regulationState: RegulationState.stable));
      await tester.pump();

      expect(find.text('Düzenli'), findsAtLeastNWidgets(1));
    });

    testWidgets('shows Yüksek Aktivasyon when high risk', (tester) async {
      await tester.pumpWidget(_buildDashboard(
        regulationState: RegulationState.highRisk,
        reading: _mockReading(stressScore: 0.85),
      ));
      await tester.pump();

      expect(find.text('Yüksek Aktivasyon'), findsAtLeastNWidgets(1));
    });

    testWidgets('shows disconnect banner when BLE disconnected', (tester) async {
      await tester.pumpWidget(_buildDashboard(
        bleState: BleConnectionState.disconnected,
        regulationState: RegulationState.noDevice,
      ));
      await tester.pump();

      expect(find.text('Cihaz bağlantısı yok'), findsOneWidget);
    });

    testWidgets('shows no interventions message when history empty', (tester) async {
      await tester.pumpWidget(_buildDashboard(history: []));
      await tester.pumpAndSettle();

      // Scroll ListView to bring LastInterventionCard into view
      await tester.dragUntilVisible(
        find.text('Henüz müdahale kaydı yok'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.text('Henüz müdahale kaydı yok'), findsOneWidget);
    });

    testWidgets('shows intervention outcome when history has entries', (tester) async {
      final history = [
        InterventionEvent(
          id: 'test-1',
          deviceId: 'test-device',
          detectedAt: DateTime.now().subtract(const Duration(hours: 1)),
          detectionMarkers: ['emg_spike'],
          interventionType: 'pressure',
          modalities: ['pressure'],
          durationSec: 90,
          intensity: 50,
          outcomeStatus: InterventionOutcome.improved,
          effectivenessPct: 80.0,
        ),
      ];
      await tester.pumpWidget(_buildDashboard(history: history));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.text('Başarılı taban çizgisine dönüş'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      expect(find.text('Başarılı taban çizgisine dönüş'), findsOneWidget);
      expect(find.textContaining('80%'), findsOneWidget);
    });

    testWidgets('shows disclaimer footer on every render', (tester) async {
      await tester.pumpWidget(_buildDashboard());
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.textContaining('tıbbi tanı'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      expect(find.textContaining('tıbbi tanı'), findsOneWidget);
    });
  });
}
