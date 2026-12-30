import 'regulation_state.dart';

enum HapticCommandType { pressure, vibration, emergencyStop }

class HapticCommand {
  const HapticCommand({
    required this.commandType,
    required this.deviceId,
    required this.sentAt,
    this.pressure = 0,
    this.vibrationMode = VibrationMode.off,
    this.vibrationIntensity = 0,
  });

  final HapticCommandType commandType;
  final String deviceId;
  final DateTime sentAt;

  // 0-100
  final int pressure;
  final VibrationMode vibrationMode;

  // 0-100
  final int vibrationIntensity;
}
