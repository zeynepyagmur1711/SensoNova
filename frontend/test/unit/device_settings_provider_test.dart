import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/domain/entities/device_config.dart';
import 'package:sensonova_mobile/presentation/providers/device_settings_provider.dart';

void main() {
  group('DeviceSettingsNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    Future<DeviceConfig> loadConfig() async {
      return container.read(editableDeviceSettingsProvider.future);
    }

    test('initial state loads mock config', () async {
      final config = await loadConfig();
      expect(config.deviceId, 'fake-device-001');
      expect(config.detectionSensitivity, DetectionSensitivity.medium);
    });

    test('updateSensitivity changes sensitivity', () async {
      await loadConfig();
      final notifier = container.read(
        editableDeviceSettingsProvider.notifier,
      );
      await notifier.updateSensitivity(DetectionSensitivity.high);

      final config = container.read(editableDeviceSettingsProvider).valueOrNull;
      expect(config?.detectionSensitivity, DetectionSensitivity.high);
    });

    test('updateVibrationIntensity changes intensity', () async {
      await loadConfig();
      final notifier = container.read(
        editableDeviceSettingsProvider.notifier,
      );
      await notifier.updateVibrationIntensity(75);

      final config = container.read(editableDeviceSettingsProvider).valueOrNull;
      expect(config?.vibrationIntensity, 75);
    });

    test('toggleAutoIntervention changes flag', () async {
      await loadConfig();
      final notifier = container.read(
        editableDeviceSettingsProvider.notifier,
      );
      await notifier.toggleAutoIntervention(false);

      final config = container.read(editableDeviceSettingsProvider).valueOrNull;
      expect(config?.autoIntervention, isFalse);
    });

    test('toggleHapticFeedback changes flag', () async {
      await loadConfig();
      final notifier = container.read(
        editableDeviceSettingsProvider.notifier,
      );
      await notifier.toggleHapticFeedback(false);

      final config = container.read(editableDeviceSettingsProvider).valueOrNull;
      expect(config?.hapticFeedbackEnabled, isFalse);
    });

    test('resetToDefaults restores defaults', () async {
      await loadConfig();
      final notifier = container.read(
        editableDeviceSettingsProvider.notifier,
      );
      await notifier.updateSensitivity(DetectionSensitivity.high);
      await notifier.updateVibrationIntensity(90);
      await notifier.resetToDefaults();

      final config = container.read(editableDeviceSettingsProvider).valueOrNull;
      expect(config?.detectionSensitivity, DetectionSensitivity.medium);
      expect(config?.vibrationIntensity, 50);
      expect(config?.autoIntervention, true);
    });
  });
}
