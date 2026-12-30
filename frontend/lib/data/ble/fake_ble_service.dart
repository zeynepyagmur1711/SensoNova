import 'dart:async';
import 'dart:math';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/haptic_command.dart';
import '../../domain/entities/sensor_reading.dart';
import '../../domain/repositories/i_ble_repository.dart';
import 'ble_service.dart';

// Fake BLE service for development, testing, and debug menu.
// Emits realistic sensor data without requiring real hardware.
// Activated via debug menu since J3 DevicePairingScreen awaits OQ-10.
class FakeBleService extends BleService {
  FakeBleService({
    this.deviceId = 'fake-device-001',
    this.emitIntervalMs = 200,
    this.enableRegulationScenario = false,
    this.autoReconnect = false,
  });

  final String deviceId;
  final int emitIntervalMs;

  /// When true, the sensor stream drives a stable→mild→high→intervention→recovery cycle.
  final bool enableRegulationScenario;

  /// When true, [disconnect] triggers an automatic reconnect loop.
  final bool autoReconnect;

  final _connectionController = StreamController<BleConnectionState>.broadcast();
  final _sensorController = StreamController<SensorReading>.broadcast();

  Timer? _emitTimer;
  Timer? _reconnectTimer;
  final _rng = Random();
  bool _isConnected = false;
  bool _isBaselineActive = false;
  bool get isBaselineActive => _isBaselineActive;
  int _reconnectAttempts = 0;

  /// Captured command history for tests and audits.
  final _capturedCommandsList = <HapticCommand>[];
  List<HapticCommand> get commands => List.unmodifiable(_capturedCommandsList);

  HapticCommand? get lastCommand =>
      _capturedCommandsList.isEmpty ? null : _capturedCommandsList.last;

  @override
  Stream<BleConnectionState> get connectionState => _connectionController.stream;

  @override
  Stream<SensorReading> get sensorStream => _sensorController.stream;

  @override
  Future<void> connect(String deviceId) async {
    _cancelReconnect();
    _connectionController.add(BleConnectionState.scanning);
    await Future.delayed(const Duration(milliseconds: 300));
    _connectionController.add(BleConnectionState.connecting);
    await Future.delayed(const Duration(milliseconds: 300));
    _connectionController.add(BleConnectionState.discoveringServices);
    await Future.delayed(const Duration(milliseconds: 200));
    _connectionController.add(BleConnectionState.subscribing);
    await Future.delayed(const Duration(milliseconds: 100));
    _connectionController.add(BleConnectionState.active);
    _isConnected = true;
    _reconnectAttempts = 0;
    _startEmitting();
  }

  @override
  Future<void> disconnect() async {
    _stopEmitting();
    _isConnected = false;
    _connectionController.add(BleConnectionState.disconnected);
    if (autoReconnect) {
      _scheduleReconnect();
    }
  }

  @override
  Future<void> writeCommand(String charUuid, List<int> bytes) async {
    if (!_isConnected) {
      throw StateError('FakeBleService: not connected');
    }
    _capturedCommandsList.add(
      HapticCommand(
        commandType: HapticCommandType.vibration,
        deviceId: deviceId,
        sentAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> sendHapticCommand(HapticCommand command) async {
    if (!_isConnected) {
      throw StateError('FakeBleService: not connected');
    }
    _capturedCommandsList.add(command);
  }

  @override
  Future<void> startBaseline() async {
    if (!_isConnected) {
      throw StateError('FakeBleService: not connected');
    }
    _isBaselineActive = true;
    await sendHapticCommand(
      HapticCommand(
        commandType: HapticCommandType.vibration,
        deviceId: deviceId,
        sentAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> stopBaseline() async {
    _isBaselineActive = false;
    await sendHapticCommand(
      HapticCommand(
        commandType: HapticCommandType.emergencyStop,
        deviceId: deviceId,
        sentAt: DateTime.now(),
      ),
    );
  }

  /// Injects a specific reading — used in tests to drive state.
  void injectReading(SensorReading reading) {
    _sensorController.add(reading);
  }

  /// Simulates an unexpected BLE disconnect for testing StatusBanner etc.
  void simulateDisconnect() {
    _stopEmitting();
    _isConnected = false;
    _connectionController.add(BleConnectionState.disconnected);
    if (autoReconnect) {
      _scheduleReconnect();
    }
  }

  /// Clears captured command history.
  void clearCommands() => _capturedCommandsList.clear();

  void _startEmitting() {
    _emitTimer?.cancel();
    _emitTimer = Timer.periodic(Duration(milliseconds: emitIntervalMs), (_) {
      _sensorController.add(_generateReading());
    });
  }

  void _stopEmitting() {
    _emitTimer?.cancel();
    _emitTimer = null;
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (_reconnectAttempts >= 5) {
      _connectionController.add(BleConnectionState.scanFailed);
      return;
    }
    final delayMs = 1000 * (1 << _reconnectAttempts);
    _reconnectAttempts++;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      _connectionController.add(BleConnectionState.scanning);
      await connect(deviceId);
    });
  }

  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  SensorReading _generateReading() {
    final t = DateTime.now();

    if (enableRegulationScenario) {
      return _scenarioReading(t);
    }

    // Slowly drifting baseline to simulate natural variation.
    final drift = sin(t.millisecondsSinceEpoch / 10000.0) * 0.1;
    return SensorReading(
      ts: t,
      emgRms: 28.5 + drift * 10 + _rng.nextDouble() * 3,
      gsrScl: 4.2 + drift * 0.5 + _rng.nextDouble() * 0.3,
      gsrScrPeaks: _rng.nextInt(3),
      hr: (72 + drift * 8 + _rng.nextDouble() * 4).round(),
      hrvRmssd: 35.0 + drift * 5,
      hrvSdnn: 40.0 + drift * 6,
      temp: 36.5 + drift * 0.2,
      imuActivity: (_rng.nextDouble() * 0.4).clamp(0.0, 1.0),
      stressScore: (0.15 + drift * 0.3 + _rng.nextDouble() * 0.05).clamp(0.0, 1.0),
      battery: AppConstants.isarOfflineBufferMaxMb > 0 ? 85 : 85,
      deviceId: deviceId,
    );
  }

  // Regulation scenario cycle: stable → mild → high → intervention active → recovery.
  // One full cycle takes ~60 seconds.
  SensorReading _scenarioReading(DateTime t) {
    final seconds = t.second + t.minute * 60;
    final phase = seconds % 60;

    late final double stressScore;
    late final double emgRms;
    late final int hr;

    if (phase < 15) {
      // Stable
      stressScore = 0.15 + _rng.nextDouble() * 0.05;
      emgRms = 28.0 + _rng.nextDouble() * 3;
      hr = 70 + _rng.nextInt(5);
    } else if (phase < 30) {
      // Mild elevation
      final progress = (phase - 15) / 15;
      stressScore = 0.15 + progress * 0.25 + _rng.nextDouble() * 0.05;
      emgRms = 28.0 + progress * 12 + _rng.nextDouble() * 3;
      hr = 70 + (progress * 15).round() + _rng.nextInt(5);
    } else if (phase < 40) {
      // High activation
      stressScore = 0.65 + _rng.nextDouble() * 0.15;
      emgRms = 48.0 + _rng.nextDouble() * 8;
      hr = 95 + _rng.nextInt(10);
    } else if (phase < 45) {
      // Intervention active (simulated by command or baseline flag)
      stressScore = 0.60 + _rng.nextDouble() * 0.10;
      emgRms = 45.0 + _rng.nextDouble() * 5;
      hr = 90 + _rng.nextInt(8);
    } else {
      // Recovery
      final progress = (phase - 45) / 15;
      stressScore = 0.65 - progress * 0.45 + _rng.nextDouble() * 0.05;
      emgRms = 48.0 - progress * 18 + _rng.nextDouble() * 3;
      hr = 95 - (progress * 20).round() + _rng.nextInt(5);
    }

    return SensorReading(
      ts: t,
      emgRms: emgRms,
      gsrScl: 4.2 + stressScore * 2 + _rng.nextDouble() * 0.3,
      gsrScrPeaks: (stressScore * 5).round(),
      hr: hr,
      hrvRmssd: max(25.0, 40.0 - stressScore * 20 + _rng.nextDouble() * 4),
      hrvSdnn: max(30.0, 45.0 - stressScore * 20 + _rng.nextDouble() * 4),
      temp: 36.5 + _rng.nextDouble() * 0.2,
      imuActivity: (stressScore * 0.8 + _rng.nextDouble() * 0.2).clamp(0.0, 1.0),
      stressScore: stressScore.clamp(0.0, 1.0),
      battery: 85,
      deviceId: deviceId,
    );
  }

  @override
  Future<void> dispose() async {
    _stopEmitting();
    _cancelReconnect();
    await _connectionController.close();
    await _sensorController.close();
  }
}
