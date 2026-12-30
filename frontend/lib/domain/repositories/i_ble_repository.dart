import '../entities/haptic_command.dart';
import '../entities/sensor_reading.dart';

enum BleConnectionState {
  idle,
  scanning,
  connecting,
  discoveringServices,
  subscribing,
  active,
  disconnected,
  scanFailed,
  connectFailed,
}

abstract interface class IBleRepository {
  Stream<BleConnectionState> get connectionState;
  Stream<SensorReading> get sensorStream;

  Future<void> connect(String deviceId);
  Future<void> disconnect();

  /// Sends a raw byte command to a BLE characteristic.
  Future<void> writeCommand(String charUuid, List<int> bytes);

  /// Sends a structured haptic command to the wristband.
  Future<void> sendHapticCommand(HapticCommand command);

  /// Starts baseline collection on the device.
  Future<void> startBaseline();

  /// Stops baseline collection on the device.
  Future<void> stopBaseline();
}
