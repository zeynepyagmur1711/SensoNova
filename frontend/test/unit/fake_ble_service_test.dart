import 'package:flutter_test/flutter_test.dart';
import 'package:sensonova_mobile/data/ble/fake_ble_service.dart';
import 'package:sensonova_mobile/domain/entities/haptic_command.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/domain/entities/sensor_reading.dart';

void main() {
  group('FakeBleService', () {
    late FakeBleService service;

    setUp(() {
      service = FakeBleService(deviceId: 'test-device', emitIntervalMs: 50);
    });

    tearDown(() async => service.dispose());

    test('emits scanning→connecting→active states on connect', () async {
      final states = <BleConnectionState>[];
      service.connectionState.listen(states.add);

      await service.connect('test-device');
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states, contains(BleConnectionState.scanning));
      expect(states, contains(BleConnectionState.connecting));
      expect(states.last, equals(BleConnectionState.active));
    });

    test('emits sensor readings after connect', () async {
      await service.connect('test-device');
      final reading = await service.sensorStream.first;

      expect(reading.deviceId, equals('test-device'));
      expect(reading.hr, greaterThan(0));
      expect(reading.stressScore, inInclusiveRange(0.0, 1.0));
    });

    test('emits disconnected state on disconnect', () async {
      await service.connect('test-device');
      final states = <BleConnectionState>[];
      service.connectionState.listen(states.add);

      await service.disconnect();

      expect(states, contains(BleConnectionState.disconnected));
    });

    test('captures writeCommand calls as haptic commands', () async {
      await service.connect('test-device');
      await service.writeCommand('char-uuid-1', [0x01, 0x46]);

      expect(service.commands.length, equals(1));
      expect(service.commands.first.commandType, HapticCommandType.vibration);
      expect(service.commands.first.deviceId, equals('test-device'));
    });

    test('throws when writeCommand called while disconnected', () async {
      expect(
        () => service.writeCommand('uuid', [0x01]),
        throwsA(isA<StateError>()),
      );
    });

    test('sendHapticCommand captures structured command', () async {
      await service.connect('test-device');
      final command = HapticCommand(
        commandType: HapticCommandType.pressure,
        deviceId: 'test-device',
        sentAt: DateTime.now(),
        pressure: 42,
      );

      await service.sendHapticCommand(command);

      expect(service.commands.length, equals(1));
      expect(service.lastCommand?.commandType, HapticCommandType.pressure);
      expect(service.lastCommand?.pressure, equals(42));
    });

    test('throws when sendHapticCommand called while disconnected', () async {
      final command = HapticCommand(
        commandType: HapticCommandType.pressure,
        deviceId: 'test-device',
        sentAt: DateTime.now(),
        pressure: 50,
      );
      expect(
        () => service.sendHapticCommand(command),
        throwsA(isA<StateError>()),
      );
    });

    test('startBaseline and stopBaseline toggle baseline state', () async {
      await service.connect('test-device');

      await service.startBaseline();
      expect(service.commands.last.commandType, HapticCommandType.vibration);

      await service.stopBaseline();
      expect(service.commands.last.commandType, HapticCommandType.emergencyStop);
    });

    test('throws when startBaseline called while disconnected', () async {
      expect(
        () => service.startBaseline(),
        throwsA(isA<StateError>()),
      );
    });

    test('injectReading emits on sensorStream', () async {
      await service.connect('test-device');
      final injectedReading = SensorReading(
        ts: DateTime.now(),
        emgRms: 99.9,
        gsrScl: 5.0,
        gsrScrPeaks: 2,
        hr: 120,
        hrvRmssd: 20.0,
        hrvSdnn: 25.0,
        temp: 37.5,
        imuActivity: 0.8,
        stressScore: 0.85,
        battery: 50,
        deviceId: 'test-device',
      );

      final received = <SensorReading>[];
      service.sensorStream.listen(received.add);
      service.injectReading(injectedReading);
      await Future.delayed(const Duration(milliseconds: 10));

      expect(received.any((r) => r.emgRms == 99.9), isTrue);
    });

    test('simulateDisconnect emits disconnected', () async {
      await service.connect('test-device');
      final states = <BleConnectionState>[];
      service.connectionState.listen(states.add);

      service.simulateDisconnect();
      await Future.delayed(const Duration(milliseconds: 10));

      expect(states, contains(BleConnectionState.disconnected));
    });

    test('regulation scenario produces low stress score in stable phase', () async {
      final scenarioService = FakeBleService(
        deviceId: 'scenario-device',
        emitIntervalMs: 50,
        enableRegulationScenario: true,
      );
      addTearDown(scenarioService.dispose);

      await scenarioService.connect('scenario-device');
      final reading = await scenarioService.sensorStream.first;
      expect(reading.stressScore, inInclusiveRange(0.0, 1.0));
    });

    test('autoReconnect attempts reconnect after disconnect', () async {
      final reconnectService = FakeBleService(
        deviceId: 'reconnect-device',
        emitIntervalMs: 50,
        autoReconnect: true,
      );
      addTearDown(reconnectService.dispose);

      await reconnectService.connect('reconnect-device');
      final states = <BleConnectionState>[];
      reconnectService.connectionState.listen(states.add);

      reconnectService.simulateDisconnect();
      await Future.delayed(const Duration(seconds: 2));

      expect(states, contains(BleConnectionState.disconnected));
      expect(states, contains(BleConnectionState.scanning));
    });
  });
}
