import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensonova_mobile/domain/entities/device_config.dart';
import 'package:sensonova_mobile/presentation/providers/device_settings_provider.dart';

/// In-memory [DeviceSettingsNotifier] for fast, hermetic widget tests.
class InMemoryDeviceSettingsNotifier extends DeviceSettingsNotifier {
  DeviceConfig _config;

  InMemoryDeviceSettingsNotifier({required DeviceConfig config})
      : _config = config;

  @override
  Future<DeviceConfig> build() async => _config;

  @override
  Future<void> updateSensitivity(DetectionSensitivity value) async {
    _config = _config.copyWith(detectionSensitivity: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> updateVibrationIntensity(int value) async {
    _config = _config.copyWith(vibrationIntensity: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> updatePressureIntensity(int value) async {
    _config = _config.copyWith(pressureIntensity: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> updateInterventionDuration(int value) async {
    _config = _config.copyWith(interventionDurationSec: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> updateRecoveryTimeout(int value) async {
    _config = _config.copyWith(recoveryTimeoutSec: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> toggleAutoIntervention(bool value) async {
    _config = _config.copyWith(autoIntervention: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> toggleHapticFeedback(bool value) async {
    _config = _config.copyWith(hapticFeedbackEnabled: value);
    state = AsyncData(_config);
  }

  @override
  Future<void> resetToDefaults() async {
    _config = const DeviceConfig(
      deviceId: 'fake-device-001',
      deviceName: 'SensoNova Wristband',
      batteryPct: 85,
      firmwareVersion: '1.2.3',
    );
    state = AsyncData(_config);
  }
}
