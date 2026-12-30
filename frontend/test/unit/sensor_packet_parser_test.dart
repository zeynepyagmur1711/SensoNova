import 'package:flutter_test/flutter_test.dart';
import 'package:sensonova_mobile/data/ble/sensor_packet_parser.dart';
import 'package:sensonova_mobile/core/errors/app_exception.dart';

void main() {
  group('SensorPacketParser', () {
    late SensorPacketParser parser;

    setUp(() => parser = SensorPacketParser());

    test('parses a valid JSON packet into SensorReading', () {
      final bytes = SensorPacketParser.buildPacket(
        deviceId: 'test-device',
        emgRms: 32.5,
        hr: 78,
        stressScore: 0.25,
        battery: 90,
      );

      final reading = parser.parse(bytes);

      expect(reading.deviceId, equals('test-device'));
      expect(reading.emgRms, closeTo(32.5, 0.001));
      expect(reading.hr, equals(78));
      expect(reading.stressScore, closeTo(0.25, 0.001));
      expect(reading.battery, equals(90));
    });

    test('ts is parsed from epoch ms', () {
      final ts = DateTime(2025, 6, 1, 12, 0, 0).millisecondsSinceEpoch;
      final bytes = SensorPacketParser.buildPacket(deviceId: 'dev', ts: ts);
      final reading = parser.parse(bytes);
      expect(reading.ts.millisecondsSinceEpoch, equals(ts));
    });

    test('throws ParseException for invalid JSON', () {
      final bytes = [123, 34, 98, 97, 100]; // '{"bad' — malformed
      expect(() => parser.parse(bytes), throwsA(isA<ParseException>()));
    });

    test('throws ParseException for empty bytes', () {
      expect(() => parser.parse([]), throwsA(isA<ParseException>()));
    });

    test('throws ParseException for missing required fields', () {
      // Valid JSON but missing 'hr' field
      final bytes = '{"ts":1000,"emg_rms":30,"device_id":"x"}'.codeUnits;
      expect(() => parser.parse(bytes), throwsA(isA<ParseException>()));
    });
  });
}
