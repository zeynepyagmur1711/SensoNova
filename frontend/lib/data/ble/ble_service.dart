import 'dart:async';

import '../../domain/entities/haptic_command.dart';
import '../../domain/entities/sensor_reading.dart';
import '../../domain/repositories/i_ble_repository.dart';

// Abstract base — FakeBleService (tests/debug) and RealBleService (production) extend this.
// Real implementation deferred until OQ-10 (GATT UUID firmware confirmation) is resolved.
abstract class BleService implements IBleRepository {
  @override
  Stream<BleConnectionState> get connectionState;

  @override
  Stream<SensorReading> get sensorStream;

  @override
  Future<void> connect(String deviceId);

  @override
  Future<void> disconnect();

  @override
  Future<void> writeCommand(String charUuid, List<int> bytes);

  @override
  Future<void> sendHapticCommand(HapticCommand command);

  @override
  Future<void> startBaseline();

  @override
  Future<void> stopBaseline();

  Future<void> dispose();
}
