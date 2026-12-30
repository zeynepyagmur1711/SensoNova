import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/device_config.dart';

/// Mock device settings — real endpoint in M6 milestone.
final deviceSettingsProvider =
    FutureProvider<DeviceConfig>((ref) async {
  await Future.delayed(const Duration(milliseconds: 200));
  return const DeviceConfig(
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
});

/// Editable device settings notifier.
///
/// In the mock implementation changes are kept in local state. When the
/// backend is ready this will PATCH `/api/devices/{id}` and refresh
/// [deviceSettingsProvider].
class DeviceSettingsNotifier extends AsyncNotifier<DeviceConfig> {
  @override
  Future<DeviceConfig> build() async {
    return ref.read(deviceSettingsProvider.future);
  }

  Future<void> updateSensitivity(DetectionSensitivity value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(detectionSensitivity: value));
  }

  Future<void> updateVibrationIntensity(int value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(vibrationIntensity: value));
  }

  Future<void> updatePressureIntensity(int value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(pressureIntensity: value));
  }

  Future<void> updateInterventionDuration(int value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(interventionDurationSec: value));
  }

  Future<void> updateRecoveryTimeout(int value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(recoveryTimeoutSec: value));
  }

  Future<void> toggleAutoIntervention(bool value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(autoIntervention: value));
  }

  Future<void> toggleHapticFeedback(bool value) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(hapticFeedbackEnabled: value));
  }

  Future<void> resetToDefaults() async {
    state = const AsyncData(DeviceConfig(
      deviceId: 'fake-device-001',
      deviceName: 'SensoNova Wristband',
      batteryPct: 85,
      firmwareVersion: '1.2.3',
    ));
  }
}

final editableDeviceSettingsProvider =
    AsyncNotifierProvider<DeviceSettingsNotifier, DeviceConfig>(
  DeviceSettingsNotifier.new,
);
