import 'dart:convert';
import '../../core/errors/app_exception.dart';
import '../../domain/entities/sensor_reading.dart';

// Parses raw BLE notify bytes (JSON payload from ESP32) into SensorReading
class SensorPacketParser {
  SensorReading parse(List<int> bytes) {
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      return SensorReading.fromJson(json);
    } on FormatException catch (e) {
      throw ParseException('Invalid sensor packet: ${e.message}');
    } catch (e) {
      throw ParseException('Failed to parse sensor packet: $e');
    }
  }

  // Helper for testing — build a valid packet
  static List<int> buildPacket({
    required String deviceId,
    int? ts,
    double emgRms = 28.5,
    double gsrScl = 4.2,
    int gsrScrPeaks = 0,
    int hr = 72,
    double hrvRmssd = 35.0,
    double hrvSdnn = 40.0,
    double temp = 36.5,
    double imuActivity = 0.2,
    double stressScore = 0.15,
    int battery = 85,
  }) {
    final payload = jsonEncode({
      'ts': ts ?? DateTime.now().millisecondsSinceEpoch,
      'emg_rms': emgRms,
      'gsr_scl': gsrScl,
      'gsr_scr_peaks': gsrScrPeaks,
      'hr': hr,
      'hrv_rmssd': hrvRmssd,
      'hrv_sdnn': hrvSdnn,
      'temp': temp,
      'imu_activity': imuActivity,
      'stress_score': stressScore,
      'battery': battery,
      'device_id': deviceId,
    });
    return utf8.encode(payload);
  }
}
