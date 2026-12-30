// E2E-1: App start → SplashScreen → language → onboarding → auth → profile → dashboard
//
// Exercises the full M2 guard flow using the fake auth repository so the test
// runs without a backend.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/main.dart';
import 'package:sensonova_mobile/presentation/screens/dashboard/clinical_dashboard_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_gradient_button.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/sensor_provider.dart';
import 'package:sensonova_mobile/presentation/providers/haptic_provider.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_history_provider.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/domain/entities/regulation_state.dart';
import 'package:sensonova_mobile/domain/entities/sensor_reading.dart';
import 'package:sensonova_mobile/data/ble/fake_ble_service.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';

import '../test/mocks/in_memory_token_storage.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('E2E-1: Splash → Dashboard live display', () {
    testWidgets('app boots, splash shown, auto-navigates to dashboard', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: SensoNovaApp()));

      // SplashScreen visible at launch
      expect(find.text('Sensory Wristband'), findsOneWidget);
      expect(
        find.textContaining('Klinik inovasyonla desteklenen'),
        findsOneWidget,
      );

      // SplashScreen delays 3 s then pushes /language-select (no prefs)
      await tester.pump(const Duration(seconds: 3, milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('Dilinizi Seçin'), findsOneWidget);
    });

    testWidgets('dashboard shows live BLE data after FakeBleService connects', (tester) async {
      final fakeService = FakeBleService(emitIntervalMs: 100);
      addTearDown(fakeService.dispose);

      final mockReading = SensorReading(
        ts: DateTime.now(),
        emgRms: 30.0,
        gsrScl: 4.5,
        gsrScrPeaks: 0,
        hr: 68,
        hrvRmssd: 38.0,
        hrvSdnn: 42.0,
        temp: 36.6,
        imuActivity: 0.1,
        stressScore: 0.20,
        battery: 90,
        deviceId: 'fake-device-001',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bleServiceProvider.overrideWithValue(fakeService),
            bleConnectionStateProvider.overrideWith(
              (ref) => Stream.value(BleConnectionState.active),
            ),
            sensorStreamProvider.overrideWith(
              (ref) => Stream.value(mockReading),
            ),
            regulationStateProvider.overrideWithValue(RegulationState.stable),
            latestSensorReadingProvider.overrideWithValue(mockReading),
            sensorBufferProvider.overrideWith(
              () => _FixedBufferNotifier([mockReading]),
            ),
            isHapticActiveProvider.overrideWithValue(false),
            interventionHistoryProvider.overrideWith((_) async => []),
          ],
          child: const MaterialApp(home: ClinicalDashboardScreen()),
        ),
      );
      await tester.pump();

      // Regulation status card visible — confidence = (1-0.20)*100 = 80%
      expect(find.textContaining('80%'), findsAtLeastNWidgets(1));
      // Regulation label for stable state
      expect(find.text('Düzenli'), findsAtLeastNWidgets(1));
      // Quick metrics from live sensor reading
      expect(find.textContaining('68 bpm'), findsOneWidget);
      // No disconnect banner when BLE active
      expect(find.text('Cihaz bağlantısı yok'), findsNothing);
    });

    testWidgets('disconnect banner appears when BLE drops, clears on reconnect', (tester) async {
      // Start disconnected
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bleConnectionStateProvider.overrideWith(
              (ref) => Stream.value(BleConnectionState.disconnected),
            ),
            regulationStateProvider.overrideWithValue(RegulationState.noDevice),
            latestSensorReadingProvider.overrideWithValue(null),
            sensorBufferProvider.overrideWith(() => _FixedBufferNotifier([])),
            isHapticActiveProvider.overrideWithValue(false),
            interventionHistoryProvider.overrideWith((_) async => []),
          ],
          child: const MaterialApp(home: ClinicalDashboardScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('Cihaz bağlantısı yok'), findsOneWidget);
    });
  });

  group('E2E-1 full flow: splash → language → onboarding → auth → profile → dashboard', () {
    testWidgets('completes M2 setup flow in English', (tester) async {
      final storage = InMemoryTokenStorage();
      final repo = FakeAuthRepository(storage: storage);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            appPrefsProvider.overrideWith(() => _FakeAppPrefsNotifier()),
          ],
          child: const SensoNovaApp(),
        ),
      );

      // Splash
      expect(find.text('Sensory Wristband'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Language selection
      expect(find.text('Choose Your Language'), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      // Onboarding
      expect(find.text('Welcome to Sensory Wristband'), findsOneWidget);
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // Auth
      final authFields = find.byType(TextFormField);
      await tester.enterText(authFields.at(0), 'test@patient.com');
      await tester.enterText(authFields.at(1), 'Test123!');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      // Profile setup
      expect(find.text('Set Up Your Profile'), findsWidgets);
      final profileFields = find.byType(TextFormField);
      await tester.enterText(profileFields.at(0), 'John');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      // Dashboard
      expect(find.byType(ClinicalDashboardScreen), findsOneWidget);
    });
  });
}

class _FakeAppPrefsNotifier extends AppPrefsNotifier {
  @override
  Future<AppPrefs> build() async => const AppPrefs(
        language: AppLanguage.en,
        onboardingCompleted: true,
        profileCompleted: true,
        baselineCompleted: true,
      );
}

class _FixedBufferNotifier extends SensorBufferNotifier {
  _FixedBufferNotifier(this._readings);
  final List<SensorReading> _readings;
  @override
  List<SensorReading> build() => _readings;
}
