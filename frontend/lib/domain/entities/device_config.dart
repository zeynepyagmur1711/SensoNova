/// Wristband device settings cached and synced with the backend.
class DeviceConfig {
  const DeviceConfig({
    required this.deviceId,
    required this.deviceName,
    this.batteryPct,
    this.firmwareVersion,
    this.lastSyncAt,
    this.autoIntervention = true,
    this.detectionSensitivity = DetectionSensitivity.medium,
    this.vibrationIntensity = 50,
    this.pressureIntensity = 50,
    this.hapticFeedbackEnabled = true,
    this.interventionDurationSec = 120,
    this.recoveryTimeoutSec = 300,
  });

  final String deviceId;
  final String deviceName;
  final int? batteryPct;
  final String? firmwareVersion;
  final DateTime? lastSyncAt;
  final bool autoIntervention;
  final DetectionSensitivity detectionSensitivity;
  final int vibrationIntensity;
  final int pressureIntensity;
  final bool hapticFeedbackEnabled;
  final int interventionDurationSec;
  final int recoveryTimeoutSec;

  DeviceConfig copyWith({
    String? deviceId,
    String? deviceName,
    int? batteryPct,
    String? firmwareVersion,
    DateTime? lastSyncAt,
    bool? autoIntervention,
    DetectionSensitivity? detectionSensitivity,
    int? vibrationIntensity,
    int? pressureIntensity,
    bool? hapticFeedbackEnabled,
    int? interventionDurationSec,
    int? recoveryTimeoutSec,
  }) {
    return DeviceConfig(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      batteryPct: batteryPct ?? this.batteryPct,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      autoIntervention: autoIntervention ?? this.autoIntervention,
      detectionSensitivity: detectionSensitivity ?? this.detectionSensitivity,
      vibrationIntensity: vibrationIntensity ?? this.vibrationIntensity,
      pressureIntensity: pressureIntensity ?? this.pressureIntensity,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      interventionDurationSec: interventionDurationSec ?? this.interventionDurationSec,
      recoveryTimeoutSec: recoveryTimeoutSec ?? this.recoveryTimeoutSec,
    );
  }
}

enum DetectionSensitivity { low, medium, high }
