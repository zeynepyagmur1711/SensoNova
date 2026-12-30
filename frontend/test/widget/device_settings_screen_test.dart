import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/core/l10n/app_localizations_en.dart';
import 'package:sensonova_mobile/domain/entities/device_config.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/device_settings_provider.dart';
import 'package:sensonova_mobile/presentation/screens/settings/device_settings_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_switch.dart';

import '../mocks/in_memory_device_settings_notifier.dart';

void _setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _buildApp({
  required DeviceSettingsNotifier notifier,
  required BleConnectionState bleState,
}) {
  return ProviderScope(
    overrides: [
      editableDeviceSettingsProvider.overrideWith(() => notifier),
      bleConnectionStateProvider.overrideWith((ref) => Stream.value(bleState)),
    ],
    child: MaterialApp(
      home: const DeviceSettingsScreen(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

DeviceConfig _sampleConfig() => const DeviceConfig(
      deviceId: 'fake-device-001',
      deviceName: 'SensoNova Wristband',
      batteryPct: 85,
      firmwareVersion: '1.2.3',
      autoIntervention: true,
      detectionSensitivity: DetectionSensitivity.medium,
      vibrationIntensity: 50,
      pressureIntensity: 50,
      hapticFeedbackEnabled: true,
      interventionDurationSec: 120,
      recoveryTimeoutSec: 300,
    );

void main() {
  group('DeviceSettingsScreen', () {
    late InMemoryDeviceSettingsNotifier notifier;

    setUp(() {
      notifier = InMemoryDeviceSettingsNotifier(config: _sampleConfig());
    });

    testWidgets('renders title and device name', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.device_title), findsOneWidget);
      expect(find.text('SensoNova Wristband'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('1.2.3'), findsOneWidget);
    });

    testWidgets('shows connected status when BLE active', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.status_connected), findsWidgets);
    });

    testWidgets('shows disconnected status when BLE inactive',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.disconnected,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.status_disconnected), findsWidgets);
    });

    testWidgets('toggles automatic supportive feedback', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final toggle = find.byType(FigmaSwitch).first;
      expect(tester.widget<FigmaSwitch>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(notifier.state.valueOrNull?.autoIntervention, isFalse);
    });

    testWidgets('changes detection sensitivity', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.intensity_medium), findsOneWidget);

      await tester.tap(find.text(l10n.intensity_high));
      await tester.pumpAndSettle();

      expect(
        notifier.state.valueOrNull?.detectionSensitivity,
        DetectionSensitivity.high,
      );
    });

    testWidgets('factory reset opens confirmation and resets config',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        notifier: notifier,
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.device_factoryReset));
      await tester.pumpAndSettle();

      expect(find.text(l10n.device_factoryResetDesc), findsOneWidget);
      expect(find.text(l10n.common_continue), findsOneWidget);

      await tester.tap(find.text(l10n.common_continue));
      await tester.pumpAndSettle();

      final config = notifier.state.valueOrNull;
      expect(config?.vibrationIntensity, 50);
      expect(config?.autoIntervention, true);
      expect(find.text(l10n.device_factoryResetDone), findsOneWidget);
    });
  });
}
